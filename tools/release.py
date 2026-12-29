"""Release and regression entry point. Python 3.8+, standard library only."""
import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
import zipfile
from concurrent.futures import ThreadPoolExecutor, as_completed
from datetime import datetime
from pathlib import Path

sys.dont_write_bytecode = True

from build_space import CASES, LONG_CASES, SIM_CASES, LOG_NAMES, directory, plain, regular, sha256, sweep, workspace
from publish import publish, release_lock
from local_host import check_launcher

ROOT = Path(__file__).resolve().parents[1]
HEADER = "Windbell automated report v1\n"


def source_fingerprints(root):
    """Track game inputs across a long export without copying the project."""
    inputs = {}
    for name in ("Main.tscn", "project.godot", "game.gd", "export_presets.cfg"):
        path = root / name
        if regular(path):
            inputs[name] = sha256(path)
    if (root / "server").is_dir():
        for path in (root / "server").iterdir():
            if regular(path) and path.name in ("Dockerfile", "Dockerfile.dockerignore", "Caddyfile",
                                               "compose.yaml", "start.sh", "season.sh", "headless.gd", "local.cmd", "README.md"):
                inputs[path.relative_to(root).as_posix()] = sha256(path)
    # Explicit roots keep QA saves, local builds and independent projects out.
    folders = [root / name for name in ("data", "design", "systems", "view", "assets", "music")]
    while folders:
        folder = folders.pop()
        if not plain(folder):
            continue
        for path in folder.iterdir():
            if not plain(path):
                continue
            if path.is_dir():
                folders.append(path)
            elif path.suffix in (".csv", ".json", ".gd", ".gdshader", ".tscn", ".tres", ".png", ".wav"):
                inputs[path.relative_to(root).as_posix()] = sha256(path)
    return inputs


def confirm_sources(root, previous):
    current = source_fingerprints(root)
    changed = sorted(key for key in previous.keys() | current.keys()
                     if previous.get(key) != current.get(key))
    if changed:
        raise ValueError("测试期间游戏文件发生变更，请重新打包。已保留原试玩包。"
                         + "、".join(changed[:5]))


def engine_path(request):
    found = shutil.which(request)
    if not found and request == "godot":
        # WinGet's desktop entry is normally a versioned console executable.
        for location in os.get_exec_path():
            if not location:
                continue
            names = sorted(Path(location).glob("Godot_v4*_console.exe"), reverse=True)
            if names:
                found = names[0]
                break
    if not found:
        raise RuntimeError("Godot not found. Supply --godot with the console executable path.")
    return Path(found).absolute()


def project_version(root):
    config = (root / "project.godot").read_text(encoding="utf-8-sig")
    match = re.search(r'^config/version="(\d+\.\d+\.\d+)"\s*$', config, re.M)
    if not match:
        raise ValueError("Expected a numeric major.minor.patch in project.godot")
    return match[1]


def previous_pack(previous, folder):
    """Read one explicitly supplied local build, without unpacking guide copies."""
    if not regular(previous):
        raise ValueError("Previous release not found: " + str(previous))
    if previous.suffix.lower() == ".exe":
        return previous
    if previous.suffix.lower() != ".zip":
        raise ValueError("Expected a trusted Windbell 1.7 through 2.2 EXE or release ZIP")
    with zipfile.ZipFile(previous) as archive:
        members = [info for info in archive.infolist() if info.filename in ("Windbell-v17.exe", "Windbell-v18.exe", "Windbell-v19.exe", "Windbell-v20.exe", "Windbell-v21.exe", "Windbell-v22.exe")]
        if len(members) != 1 or not members[0].file_size:
            raise ValueError("Expected one Windbell-v17.exe, Windbell-v18.exe, Windbell-v19.exe, Windbell-v20.exe, Windbell-v21.exe or Windbell-v22.exe at the root of the ZIP")
        target = folder / "upgrade.exe"
        with archive.open(members[0]) as source, target.open("xb") as output:
            shutil.copyfileobj(source, output, 1024 * 1024)
        return target


class Runner:
    def __init__(self, root, folder, opts):
        self.root, self.folder, self.opts = root, folder, opts
        self.started = time.monotonic()
        self.lines = [datetime.now().isoformat(timespec="seconds")]

    def prepare(self):
        self.version = project_version(self.root)
        self.engine = engine_path(self.opts.godot)
        self.lines.extend([self.version, str(self.engine)])
        self.command("release safeguards", [sys.executable, "-B", "-X", "utf8",
                                            "tests/test_release.py"], godot=False)

    def say(self, text):
        self.lines.append(text)
        print(text, flush=True)

    def save_report(self, error):
        # At most a success and a failure per command. Never include executables
        # or save files in a report, even when verbose console logging is enabled.
        status = "failed" if error else "passed"
        reports = directory(self.root, "local-archive", "reports")
        target = reports / (self.opts.action + "-" + status + ".log")
        if regular(target):
            with target.open("rb") as stream:
                if stream.read(len(HEADER)) != HEADER.encode():
                    raise ValueError("Preserving unrecognized report " + str(target))
        if error:
            self.lines.append("FAIL " + error)
        self.lines.append("%s in %.1fs" % (status, time.monotonic() - self.started))
        tmp = self.folder / "report.tmp"
        tmp.write_bytes((HEADER + "\n".join(self.lines) + "\n").encode("utf-8"))
        tmp.replace(target)
        print("报告已保存", target, flush=True)

    def command(self, title, args, *, cwd=None, export=False, godot=True, profile=None):
        env = os.environ.copy()
        if godot:
            env["WINDBELL_RUN_ID"] = self.folder.name[3:]
            if not export:  # real editor templates are needed for --export-release
                profile = profile or (self.folder / "profile")
                if profile.parent != self.folder or not plain(profile) or not profile.is_dir():
                    raise ValueError("Test profiles must stay in the owned workspace")
                profile = str(profile)
                env.update(APPDATA=profile, LOCALAPPDATA=profile, XDG_DATA_HOME=profile,
                           XDG_CONFIG_HOME=profile, XDG_CACHE_HOME=profile)
            log = self.folder / ("godot-" + title + ".log" if title in LOG_NAMES else "godot.log")
            if regular(log):
                log.unlink()
            args = [self.engine, "--log-file", log, *args]
        start = time.monotonic()
        proc = subprocess.run([str(a) for a in args], cwd=cwd or self.root, env=env,
                              stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                              encoding="utf-8", errors="replace", timeout=5400 if title.startswith(("simulate", "upstream", "voyage")) else 1800,
                              creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
        lines = proc.stdout.splitlines()
        summary = [s for s in lines if re.search(r"\b(PASS|SOAK|WARNING)\b", s)]
        bad = [s for s in lines if re.search(r"\b(ERROR|FAIL|FAILED)\b", s)]
        # Keep each test's heading and details together even with parallel workers.
        heading = "[%s %.1fs]" % (title, time.monotonic() - start)
        self.lines.extend([heading] + (lines if self.opts.keep_logs else summary))
        if proc.returncode or bad or (not export and not any("PASS" in s for s in summary)):
            details = "\n".join(dict.fromkeys(bad[:15] + lines[-50:]))
            raise RuntimeError("%s (exit %d)\n%s" % (title, proc.returncode, details))
        if summary:
            print("\n".join(summary), flush=True)

    def script(self, case, *args, graphics=False):
        flags = (["--audio-driver", "Dummy", "--position", "-2300,-1200", "--resolution",
                  "960x540"] if graphics else ["--headless"])
        script = "design/build.gd" if case == "database" else "tests/" + case + ".gd"
        flags += ["--path", self.root, "--quit-after", "600", "--script", script]
        if args:
            flags.extend(["--", *args])
        title = "-".join((case, *args)) if (case, *args) in LONG_CASES else case
        self.command(title, flags)

    def package_check(self, package):
        self.command("package", ["--headless", "--main-pack", package, "--quit-after", "200",
                                 "--script", self.root / "tests/package.gd", "--",
                                 self.folder / "saves", self.version,
                                 sha256(self.root / "data/balance.json")], cwd=self.folder)

    def peer_check(self, package=None):
        """Two independent game processes, never listening on a LAN interface."""
        for mode in ("full", "selection"):
            self.peer_series(package, mode)

    def peer_series(self, package, mode):
        location = ["--main-pack", package] if package else ["--path", self.root]
        flags = ["--headless", *location, "--quit-after", "200",
                 "--script", self.root / "tests/peers.gd", "--", self.folder]
        with ThreadPoolExecutor(max_workers=2) as pool:
            peers = [pool.submit(self.command, "peer-" + role, [*flags, role, mode], cwd=self.folder)
                     for role in ("host", "guest")]
            for task in as_completed(peers):
                task.result()
        traces = [self.folder / ("peer-%s.json" % role) for role in ("host", "guest")]
        if not all(regular(path) and path.stat().st_size for path in traces) or sha256(traces[0]) != sha256(traces[1]):
            raise RuntimeError("PvP peers disagree on turn checks, scores or battle history")
        self.say("PASS PvP " + mode + " peer traces agree across processes")
        # Reuse this work area only after both processes have exited.
        for path in [*traces, self.folder / "peer-port.txt"]:
            if regular(path):
                path.unlink()

    def network_players(self, package=None, extra=()):
        """Replace the guest process halfway through the first match."""
        location = ["--main-pack", package] if package else ["--path", self.root]
        flags = ["--headless", *location, "--script", self.root / "tests/network.gd", "--", self.folder]
        with ThreadPoolExecutor(max_workers=1) as pool:
            host = pool.submit(self.command, "network-host", [*flags, "host", *extra], cwd=self.folder)
            for stage in ("restart", "resume"):
                self.command("network-guest", [*flags, stage, *extra], cwd=self.folder)
            host.result()
        files = [self.folder / ("network-%s.json" % role) for role in ("host", "guest")]
        if not all(regular(p) and p.stat().st_size for p in files) or sha256(files[0]) != sha256(files[1]):
            raise RuntimeError("Public PvP clients disagree on ordered teams, seeds or results")
        self.say("PASS NETWORK identical friend, quick and ranked series after guest process restart")
        for path in [*files, self.folder / "network-resume.json", self.folder / "network-code.txt"]:
            if regular(path):
                path.unlink()

    def network_check(self, package=None, proxy=None):
        """Real process restarts and match decisions. No external endpoint or player profile."""
        location = ["--main-pack", package] if package else ["--path", self.root]
        flags = ["--headless", *location, "--script", self.root / "tests/network.gd", "--", self.folder]
        with ThreadPoolExecutor(max_workers=1) as pool:
            server = pool.submit(self.command, "network-server", [*flags, "server"], cwd=self.folder)
            try:
                self.network_players(package, proxy(self.folder) if proxy else [])
            finally:
                (self.folder / "network-stop.txt").write_text("stop", encoding="ascii")
            server.result()

    def seat_check(self, package=None):
        """Inspect real profile filenames while keeping all writes in an empty temporary home."""
        location = ["--main-pack", package] if package else ["--path", self.root]
        with tempfile.TemporaryDirectory(dir=self.folder, prefix="seats-") as profile:
            self.command("two seats", ["--headless", *location, "--quit-after", "180",
                                      "--script", self.root / "tests/seats.gd", "--", profile],
                         cwd=self.folder, profile=Path(profile))

    def upgrade_check(self, previous, current):
        """Let the trusted older build write the fixture, never the live player profile."""
        for build in (previous_pack(previous, self.folder), current):
            args = ["--main-pack", build] if build else ["--path", self.root]
            self.command("upgrade", ["--headless", *args, "--quit-after", "200",
                                     "--script", self.root / "tests/upgrade.gd", "--",
                                     self.folder], cwd=self.folder)

    def run_suites(self, cases, long=False):
        jobs = self.opts.jobs
        self.say("运行 %d 组%s，最多同时运行 %d 组" % (len(cases), "长流程测试" if long else "游戏测试", jobs))
        if jobs == 1:
            for case in cases:
                self.script(*case)
        else:
            # Each headless test has its own log and PID-qualified save. Wait for
            # running workers to exit before the enclosing workspace is removed.
            with ThreadPoolExecutor(max_workers=jobs) as pool:
                pending = []
                try:
                    for case in cases:
                        pending.append(pool.submit(self.script, *case))
                    for done in as_completed(pending):
                        done.result()
                finally:
                    for job in pending:
                        job.cancel()
        self.say("PASS %d %s suites" % (len(cases), "long" if long else "game"))

    def preview(self):
        # Publish a new CSV only after re-reading every row and checking for
        # input changes. A failed Godot process leaves the old file untouched.
        self.script("database", "--check")
        target = self.root / "design" / "preview.csv"
        if not regular(target):
            raise ValueError("Expected a plain design/preview.csv")
        sources = [self.root / name for name in ("data/balance.json", "systems/catalog.gd",
                   "systems/combat.gd", "systems/trial.gd", "tests/simulate.gd")] + [target]
        before = [sha256(path) for path in sources]
        self.run_suites(SIM_CASES, long=True)
        self.script("simulate", "--merge", "--stage", "--write")
        self.script("simulate", "--merge", "--stage", "--check")
        self.script("database", "--check")
        staged = self.folder / "preview.csv.tmp"
        if not regular(staged) or not staged.stat().st_size:
            raise ValueError("Missing the verified balance report")
        if before != [sha256(path) for path in sources]:
            raise ValueError("Simulation inputs changed. Preserving design/preview.csv")
        staged.replace(target)
        self.say("PASS PREVIEW design/preview.csv")

    def game_suites(self):
        self.run_suites([(case,) for case in CASES])

    def checks(self, package=None, guides=False, skip=False):
        self.script("database", "--check")
        if guides:
            self.command("guide freshness", ["node", "tools/refresh-guides.cjs", "--check"], godot=False)
        if package:
            if not regular(package):
                raise ValueError("Package not found: " + str(package))
            self.package_check(package)
        if self.opts.upgrade_from:
            self.upgrade_check(self.opts.upgrade_from, package)
        if not skip:
            if not (self.root / ".godot/imported").is_dir():
                self.say("Importing resources on first run")
                self.command("import", ["--headless", "--path", self.root, "--import"], export=True)
            self.game_suites()
            self.peer_check(package)
            self.network_check(package)
            self.seat_check(package)
            if self.opts.long:
                self.run_suites(LONG_CASES, long=True)
                self.script("simulate", "--merge", "--check")
            if guides:
                self.script("almanac", self.folder)
                self.command("almanac comparison", ["node", "tools/test-guides.cjs",
                                                    self.folder / "expected.json"], godot=False)
        if self.opts.graphics:  # optional interactive rendering checks
            self.script("pointer", graphics=True)
            self.script("hitboxes", graphics=True)
            self.script("league_ui", graphics=True)
            self.script("online_ui", graphics=True)
            self.script("sand_ui", graphics=True)
            self.script("tour_ui", graphics=True)
            self.script("south_ui", graphics=True)
            self.script("tower", graphics=True)

    def bundle(self):
        sources = source_fingerprints(self.root)
        package = self.opts.package
        if package is None:
            package = self.folder / "game.exe"
            self.say("正在独立工作区导出 Windows 游戏，请稍候")
            self.command("export", ["--headless", "--path", self.root,
                                   "--export-release", "Windows", package], export=True)
        if package.suffix.lower() != ".exe" or not regular(package):
            raise ValueError("Expected a Windows .exe: " + str(package))
        self.tested_digest = sha256(package)
        self.checks(package, guides=True, skip=self.opts.skip_game_checks)
        if not self.opts.skip_game_checks:
            check_launcher(self, package)
        notices = self.folder / "notices.txt"
        self.command("attribution", ["--headless", "--path", self.root, "--script",
                                     "tools/notices.gd", "--quit-after", "40", "--", notices])
        confirm_sources(self.root, sources)
        self.say("PASS SOURCE %d game inputs unchanged" % len(sources))
        publish(self, package, notices)


def arguments(argv):
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="action", required=True)
    clean = commands.add_parser("clean", help="inspect or reclaim abandoned owned workspaces")
    clean.add_argument("--dry-run", action="store_true")
    for name in ("check", "bundle", "data", "preview"):
        sub = commands.add_parser(name)
        sub.add_argument("--godot", default="godot")
        sub.add_argument("--keep-logs", action="store_true", help="keep full console output in the rolling report")
        if name == "data":
            continue
        if name == "preview":
            sub.add_argument("--jobs", type=int, choices=range(1, 5), default=2)
            continue
        sub.add_argument("--package", type=lambda value: Path(os.path.abspath(value)))
        sub.add_argument("--upgrade-from", type=lambda value: Path(os.path.abspath(value)),
                         help="test 2.1/2.2 continuity or old save isolation against a trusted Windbell 1.7 through 2.2 EXE or ZIP in isolation")
        sub.add_argument("--long", action="store_true")
        sub.add_argument("--jobs", type=int, choices=range(1, 5), default=2 if (os.cpu_count() or 1) >= 4 else 1,
                         help="parallel headless game tests, use 1 for serial execution")
        sub.add_argument("--graphics", action="store_true")
        if name == "check":
            sub.add_argument("--with-guides", action="store_true")
        else:
            sub.add_argument("--skip-game-checks", action="store_true",
                             help="skip suites, retain database, guide and package checks")
    opts = parser.parse_args(argv)
    if getattr(opts, "skip_game_checks", False) and opts.long:
        parser.error("Choose either --long or --skip-game-checks")
    return opts


def main(argv=None):
    opts = arguments(argv)
    if opts.action == "clean":
        print("Abandoned runs:", sweep(ROOT, opts.dry_run))
        return
    with workspace(ROOT) as folder:
        runner = Runner(ROOT, folder, opts)
        error = ""
        try:
            runner.prepare()
            if opts.action == "check":
                runner.checks(opts.package, opts.with_guides)
            else:
                with release_lock(ROOT):
                    if opts.action == "data":
                        runner.script("database")
                    elif opts.action == "preview":
                        runner.preview()
                    else:
                        runner.bundle()
        except BaseException as exc:
            error = str(exc) or type(exc).__name__
            raise
        finally:
            try:
                runner.save_report(error)
            except (OSError, ValueError) as exc:
                print("Report not written:", exc, file=sys.stderr)


if __name__ == "__main__":
    for output in (sys.stdout, sys.stderr):
        if hasattr(output, "reconfigure"):
            output.reconfigure(errors="replace")
    try:
        main()
    except KeyboardInterrupt:
        sys.exit("Cancelled")
    except (OSError, ValueError, RuntimeError, subprocess.SubprocessError, zipfile.BadZipFile) as exc:
        sys.exit("FAIL: " + str(exc))
