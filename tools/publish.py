"""Verified Windows bundles. Only a recorded and unmodified release can retire."""
import json
import re
import shutil
from contextlib import contextmanager
from zipfile import BadZipFile, ZIP_DEFLATED, ZipFile

from build_space import directory, lock, regular, sha256

FORMAT = "Windbell release v1"
VERSION = re.compile(r"[0-9]+\.[0-9]+\.[0-9]+")
DIGEST = re.compile(r"[0-9a-f]{64}")
GUIDES = ("出发之前.html", "星灵形态图鉴.html", "野外手册.html")


def names(version):
    if not VERSION.fullmatch(version):
        raise ValueError("Bad release version")
    major, minor, _ = version.split(".")
    return "Windbell-v" + major + minor + ".exe", "Windbell-v" + version + "-Windows.zip"


# Versioned allowlist. Only the server's code and the shared balance data
# belong in the deployment kit. Never include a local .env, certificate,
# player identity, generated log, or season ledger in a public bundle.
SERVER20 = """
project.godot data/balance.json
systems/catalog.gd systems/combat.gd systems/trial.gd systems/league_rules.gd
systems/league_coach.gd systems/league_match.gd systems/league_selection.gd
systems/online/wire.gd systems/online/ladder.gd systems/online/contest.gd
systems/online/hub.gd systems/online/server.gd
server/headless.gd server/Caddyfile server/compose.yaml server/start.sh server/season.sh
server/Dockerfile server/Dockerfile.dockerignore
""".split()


def server_files(root, version):
    if int(version.split(".")[0]) < 2:
        return {}
    return {"本机开服.cmd": root / "server" / "local.cmd",
            "自建服务器.txt": root / "server" / "README.md",
            **{"windbell-server/" + path: root / path for path in SERVER20}}


def entries(root, version, package, notices):
    edition = version.rsplit(".", 1)[0]
    return {
        names(version)[0]: package,
        **{name: root / "docs" / name for name in GUIDES},
        "试玩指南.txt": root / "docs" / ("风铃湾V" + edition + "试玩指南.md"),
        "LICENSE.txt": root / "LICENSE",
        "GODOT-LICENSES.txt": notices,
        **server_files(root, version),
    }


def contents(path, expected_names):
    """No extraction. Reject extra or duplicate entries, including case variants."""
    with ZipFile(path) as archive:
        if sorted(archive.namelist()) != sorted(expected_names):
            raise ValueError("Unrecognized archive, preserved: " + str(path))
        result = {}
        for item in archive.infolist():
            with archive.open(item) as reader:
                result[item.filename] = sha256(reader)
        return result


def make_zip(target, sources, digests):
    with ZipFile(target, "x", compression=ZIP_DEFLATED, compresslevel=6) as archive:
        for name, source in sources.items():
            archive.write(source, name)
    if contents(target, sources) != digests:
        raise ValueError("Staged ZIP changed or failed verification")


def read_receipt(path):
    if not regular(path):
        return {}
    record = json.loads(path.read_text(encoding="utf-8"))

    def valid(value):
        return isinstance(value, str) and DIGEST.fullmatch(value)

    if (not isinstance(record, dict) or record.get("format") != FORMAT
            or set(record) != {"format", "version", "exe", "zip", "previous"}
            or not isinstance(record["version"], str) or not VERSION.fullmatch(record["version"])
            or not valid(record["exe"]) or not valid(record["zip"])
            or (record["previous"] is not None and not valid(record["previous"]))):
        raise ValueError("Unrecognized release receipt, preserved: " + str(path))
    return record


def file_digest(path):
    return sha256(path) if regular(path) else None


def copy_verified(source, target, digest, folder):
    if regular(target):
        if sha256(target) != digest:
            raise ValueError("Preserving a different archive: " + str(target))
        return False
    staged = folder / "backup.tmp"
    shutil.copyfile(source, staged)
    if sha256(staged) != digest:
        raise ValueError("Release changed during backup")
    if regular(target):
        raise ValueError("Backup destination already exists")
    staged.rename(target)
    return True


def retire(runner, previous, current):
    """One older ZIP per version. Never search for arbitrary old releases."""
    if not previous or previous["version"] == current["version"]:  # same patch uses rollback instead
        return
    root = runner.root
    old_exe, old_zip = names(previous["version"])
    new_exe, _ = names(current["version"])
    source = root / "Play" / old_zip
    if not regular(source) or sha256(source) != previous["zip"]:
        runner.say("KEEP old release: archive missing or edited")
        return
    members = (old_exe, *GUIDES, "试玩指南.txt", "LICENSE.txt", "GODOT-LICENSES.txt", *server_files(root, previous["version"]))
    if contents(source, members)[old_exe] != previous["exe"]:
        raise ValueError("Old executable is not recoverable from its ZIP")
    saved = directory(root, "local-archive", "versions") / old_zip
    created = copy_verified(source, saved, previous["zip"], runner.folder)
    if file_digest(saved) != previous["zip"] or file_digest(source) != previous["zip"]:
        raise ValueError("Old ZIP changed during archiving")
    try:
        source.unlink()
    except OSError:
        # A ZIP open in Explorer can deny deletion. Don't leave two copies.
        if created and file_digest(source) == file_digest(saved) == previous["zip"]:
            saved.unlink()
        raise
    runner.say("ARCHIVED " + str(saved))
    loose = root / "Play" / old_exe
    # Patches can share an executable name. Never touch the caller's input.
    if old_exe != new_exe and loose != runner.opts.package and regular(loose):
        if sha256(loose) == previous["exe"]:
            loose.unlink()
        else:
            runner.say("KEEP locally changed " + loose.name)


def restore(applied):
    # A locked destination must not prevent restoring the other file.
    failures = []
    for new, dest, undo, old_hash, new_hash in reversed(applied):
        try:
            now = file_digest(dest)
            if now not in (old_hash, new_hash) or (undo and file_digest(undo) != old_hash):
                raise ValueError("Unexpected content at " + str(dest))
            if now == old_hash:
                if undo:
                    undo.unlink()  # replace failed, the original never moved
            elif undo:
                undo.replace(dest)
            else:
                dest.replace(new)
        except (OSError, ValueError) as exc:
            failures.append("%s, retained %s" % (exc, undo or dest))
    if failures:
        raise RuntimeError("Manual recovery required: " + " / ".join(failures))


@contextmanager
def release_lock(root):
    """Hold this from before export through the final publish or rollback."""
    play = directory(root, "Play")
    # The tracked, empty .gdignore also provides an OS-level publisher lock.
    guard = play / ".gdignore"
    if not regular(guard):
        guard.touch(exist_ok=False)
    with guard.open("rb") as lease:
        try:
            lock(lease)
        except OSError as exc:
            raise RuntimeError("已有发布或数据更新正在运行，请等它完成后再试。") from exc
        yield


def publish(runner, package, notices):
    play = directory(runner.root, "Play")
    root, folder, version = runner.root, runner.folder, runner.version
    exe_name, zip_name = names(version)
    exe, target = play / exe_name, play / zip_name
    exporting = runner.opts.package is None
    metadata = directory(root, "local-archive", "reports") / "last-release.json"
    previous = read_receipt(metadata)
    sources = entries(root, version, package, notices)
    for path in sources.values():
        if not regular(path):
            raise ValueError("Missing or unsafe release input: " + str(path))
    digests = {name: sha256(path) for name, path in sources.items()}
    if runner.tested_digest != digests[exe_name]:
        raise ValueError("Executable changed after tests")
    live_exe = file_digest(exe)
    live_zip = file_digest(target)
    if not exporting and live_exe and live_exe != digests[exe_name]:
        raise ValueError("Supplied EXE differs from the installed EXE, preserved: " + str(exe))
    if previous and tuple(map(int, previous["version"].split("."))) > tuple(map(int, version.split("."))):
        raise ValueError("A newer release is installed, preserved: " + previous["version"])
    installed = contents(target, sources) if live_zip else {}
    change_zip = installed != digests
    change_exe = exporting and live_exe != digests[exe_name]
    same_version = previous.get("version") == version
    if change_zip and live_zip:
        if same_version and live_zip != previous["zip"]:
            raise ValueError("ZIP edited outside the pipeline, preserved: " + str(target))
        if not same_version:
            raise ValueError("Unrecognized existing ZIP, preserved: " + str(target))
    if change_exe and live_exe:
        # Before replacing an existing standalone EXE we need a verified,
        # recoverable copy, either in this ZIP or the previous patch's ZIP.
        covered = installed.get(exe_name) == live_exe
        if previous and not same_version and names(previous["version"])[0] == exe_name:
            other = play / names(previous["version"])[1]
            covered = (regular(other) and sha256(other) == previous["zip"]
                       and contents(other, sources)[exe_name] == live_exe)
        if not covered:
            raise ValueError("Unarchived EXE, preserved: " + str(exe))

    candidate = folder / "bundle.zip"
    if change_zip:
        make_zip(candidate, sources, digests)
    else:
        runner.say("REUSE " + zip_name + " (all entries identical)")
    digest = sha256(candidate) if change_zip else live_zip
    old_backup = previous.get("previous")
    backup = live_zip if live_zip and change_zip else old_backup
    receipt = {"format": FORMAT, "version": version, "exe": digests[exe_name],
               "zip": digest, "previous": backup}
    staged = folder / "receipt.tmp"
    if previous != receipt:
        staged.write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")

    if file_digest(exe) != live_exe or file_digest(target) != live_zip:
        raise ValueError("Release changed during publishing, retry")
    if sha256(package) != digests[exe_name]:
        raise ValueError("Package changed during publishing, retry")

    # Each replacement has a verified undo file until the receipt commits.
    # A hard stop leaves manual recovery copies outside the scratch allowlist.
    changes = []
    rollback = None
    if change_zip:
        if live_zip:
            rollback = directory(root, "local-archive", "rollback") / (live_zip + ".zip")
        changes.append((candidate, target, live_zip, digest, rollback))
    if change_exe:
        changes.append((package, exe, live_exe, digests[exe_name], None))
    applied = []
    try:
        for new, dest, old_hash, new_hash, archive in changes:
            undo = None
            if old_hash:
                if archive and copy_verified(dest, archive, old_hash, folder):
                    undo = archive
                else:
                    undo = folder / ("original" + dest.suffix)
                    copy_verified(dest, undo, old_hash, folder)
            applied.append((new, dest, undo, old_hash, new_hash))
            try:
                new.replace(dest)
            except PermissionError as exc:
                raise PermissionError(
                    "无法替换 %s。请关闭占用文件的游戏或压缩软件，检查写入权限后重试。%s"
                    % (dest.name, exc)
                ) from exc
            if sha256(dest) != new_hash:
                raise ValueError("Published file did not match " + dest.name)
        if previous != receipt:
            if read_receipt(metadata) != previous:
                raise ValueError("Release receipt changed during publishing")
            staged.replace(metadata)
    except BaseException:
        restore(applied)
        raise

    runner.say("PASS BUNDLE %s %d entries" % (zip_name, len(sources)))
    runner.say("SHA256 " + digest.upper())
    try:
        for _, _, undo, old_hash, _ in applied:
            if undo and undo != rollback and file_digest(undo) == old_hash:
                undo.unlink()
        if exporting or live_exe:
            retire(runner, previous, receipt)
        if old_backup and old_backup != backup:
            base = directory(root, "local-archive", "rollback", create=False)
            if base:
                expired = base / (old_backup + ".zip")
                if file_digest(expired) == old_backup:
                    expired.unlink()
    except (OSError, ValueError, BadZipFile) as error:
        runner.say("KEEP previous release: " + str(error))
