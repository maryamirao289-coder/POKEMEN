"""Exercise the Windows launcher on a fresh export, with disposable profiles."""
import json
import os
import shutil
import socket
import subprocess
import tempfile
import time
from pathlib import Path

from publish import names


def listening(port):
    with socket.socket() as probe:
        probe.settimeout(0.25)
        return probe.connect_ex(("127.0.0.1", port)) == 0


def lost_console(exe, env, port):
    # Closing a terminal may prevent the PowerShell finally block from running.
    # The game must still release its socket without an explicit stop byte.
    with socket.socket() as owner:
        owner.bind(("127.0.0.1", 0))
        owner.listen(1)
        owner.settimeout(25)
        args = [exe, "--headless", "--", "--arena-server", "--console-port", str(owner.getsockname()[1])]
        proc = subprocess.Popen(args, cwd=exe.parent, env=env, creationflags=subprocess.CREATE_NO_WINDOW)
        try:
            with owner.accept()[0] as channel:
                channel.settimeout(10)
                if channel.recv(1) != b"\x01" or not listening(port):
                    raise RuntimeError("No response from Windows dedicated server")
            if proc.wait(timeout=10) or listening(port):
                raise RuntimeError("Windows server did not exit with its owner")
        finally:
            if proc.poll() is None:
                proc.terminate()
                proc.wait(timeout=10)


def check_game_window(exe, env):
    # Exercise release-template startup, rendering and audio teardown without
    # a custom test scene or a real player's profile. Keep the window hidden.
    info = subprocess.STARTUPINFO()
    info.dwFlags |= subprocess.STARTF_USESHOWWINDOW
    info.wShowWindow = subprocess.SW_HIDE
    logfile = exe.parent / "title.log"
    args = [exe, "--verbose", "--log-file", logfile, "--audio-driver", "Dummy",
            "--position", "-2300,-1200", "--resolution", "960x540", "--quit-after", "120"]
    proc = subprocess.run(args, cwd=exe.parent, env=env, timeout=60, startupinfo=info,
                          creationflags=subprocess.CREATE_NO_WINDOW, stdin=subprocess.DEVNULL,
                          stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    text = proc.stdout.decode("utf-8", "replace")
    if logfile.is_file():
        text += logfile.read_text(encoding="utf-8", errors="replace")
    if proc.returncode or "res://music/" not in text or "ERROR:" in text or "leaked at exit" in text:
        raise RuntimeError("Exported title or audio cleanup failed: " + text[-1500:])
    if any(Path(env["APPDATA"]).rglob("windbell*.json*")):
        raise RuntimeError("Opening the title created a player save")


def startup_failures(script, env, port, ledger):
    """A port conflict must never look ready. A damaged season is read-only."""
    def start(settings):
        return subprocess.run([os.environ["ComSpec"], "/d", "/c", script.name],
                              input=b"\r\n\r\n", stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                              timeout=50, cwd=script.parent, env=settings, creationflags=subprocess.CREATE_NO_WINDOW)

    with socket.socket() as occupied:
        occupied.setsockopt(socket.SOL_SOCKET, socket.SO_EXCLUSIVEADDRUSE, 1)
        occupied.bind(("127.0.0.1", port))
        occupied.listen(1)
        conflict = start(env)
        if conflict.returncode == 0 or b"ws://127.0.0.1:" in conflict.stdout or ledger.exists():
            raise RuntimeError("The launcher reported success on an occupied game port")
    broken = script.parent / "incomplete" / ledger.name
    broken.parent.mkdir()
    sample = b'{"incomplete":'
    broken.write_bytes(sample)
    warning = start(dict(env, WINDBELL_RANK_DIR=str(broken.parent)))
    if (warning.returncode or b"Ranked play unavailable" not in warning.stdout or
            broken.read_bytes() != sample or listening(port)):
        raise RuntimeError("Bad ledger was not preserved in practice-only mode")


def check_launcher(runner, package):
    # Only a new local export is executed. Never start an EXE supplied via
    # --package or --upgrade-from and never interact with a running game host.
    if os.name != "nt" or runner.opts.package is not None or package != runner.folder / "game.exe":
        return
    balance = json.loads((runner.root / "data/balance.json").read_text(encoding="utf-8"))
    port = balance["relay"][0]["port"]
    season = balance["ladder_rules"][0]["season"]
    with socket.socket() as probe:
        try:
            probe.bind(("127.0.0.1", port))
        except OSError:
            runner.say("SKIP Windows launcher test, local port %s is unavailable" % port)
            return
    with tempfile.TemporaryDirectory(dir=runner.folder, prefix="service-") as tmp:
        stage = Path(tmp)
        exe = stage / names(runner.version)[0]
        try:
            os.link(package, exe)
        except OSError:
            shutil.copyfile(package, exe)
        script = stage / "本机开服.cmd"
        shutil.copyfile(runner.root / "server/local.cmd", script)
        home = stage / "profile"
        home.mkdir()
        ledger = stage / "ratings" / ("season-%d.jsonl" % season)
        env = os.environ.copy()
        for key in ("APPDATA", "LOCALAPPDATA", "HOME", "XDG_DATA_HOME", "XDG_CONFIG_HOME", "XDG_CACHE_HOME"):
            env[key] = str(home)
        env.update(WINDBELL_RANK_DIR=str(ledger.parent), WINDBELL_BEHIND_PROXY="")
        if runner.opts.graphics:
            check_game_window(exe, env)
            runner.say("PASS Windows EXE graphical title, 120 frames, no unintended save or audio leak")
        if runner.opts.long:
            startup_failures(script, env, port, ledger)
            runner.say("PASS Windows launcher detects a busy port and preserves a damaged season")
        proc = subprocess.Popen([os.environ["ComSpec"], "/d", "/c", script.name], cwd=stage, env=env,
                                stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                creationflags=subprocess.CREATE_NO_WINDOW)
        try:
            deadline = time.monotonic() + 30
            while not ledger.is_file() and proc.poll() is None and time.monotonic() < deadline:
                time.sleep(0.1)
            if not ledger.is_file() or ledger.stat().st_size or not listening(port):
                raise RuntimeError("Windows launcher did not start its own empty season")
            if runner.opts.long:
                (runner.folder / "network-port.txt").write_text(str(port), encoding="ascii")
                runner.network_players(exe)
                games = ledger.read_text(encoding="utf-8").splitlines()
                if len(games) != 1 or json.loads(games[0])["reason"] != 0:
                    raise RuntimeError("Expected a single normally completed ranked match")
            else:
                time.sleep(1.5)
                if proc.poll() is not None or not listening(port):
                    raise RuntimeError("Windows server exited early")
        finally:
            try:
                log, _ = proc.communicate(b"\r\n\r\n", timeout=20)
            except subprocess.TimeoutExpired:
                proc.terminate()
                proc.wait(timeout=10)
                raise
            if proc.returncode or b"ws://127.0.0.1:" not in log or listening(port):
                raise RuntimeError("Windows launcher failed: " + log.decode("utf-8", "replace")[:800])
        lost_console(exe, env, port)
        runner.say("PASS Windows EXE + launcher, ledger, Enter shutdown and lost console cleanup")
