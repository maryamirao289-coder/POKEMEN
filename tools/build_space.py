"""Owned scratch space shared by Windbell tests and Windows publishing."""
import contextlib
import hashlib
import os
import re
import stat
import time
import uuid
from pathlib import Path

RUN = re.compile(r"wb-[a-f0-9]{32}")
MARKER = ".windbell-run"
DAY = 24 * 60 * 60
# Shared registry of parallel game suites and their permitted scratch names.
CASES = """
baseline badges tower v4 story realm harbor cave ocean interface guide journey omens storage
controls terrain combat paths campaign menus collection objectives postgame trials
remedies calendar hud bake survey targets techniques workshop postal chart portraits
folio album history optics mailguard capture firststeps audio reserve prepare refit transfer boxes
rail manuals river fishways update8 museum finder league link sand update9 online socket pool tour update20 south bindings south_route
""".split()
UI_CASES = ["visual", "league_ui", "sand_ui", "online_ui", "tour_ui", "south_ui"]
# Schedule the longest jobs first. Include arguments in the log names so
# both voyage routes can run together without deleting one another's logs.
SIM_CASES = tuple(("simulate", "--part=" + str(i)) for i in range(4))
# Keep one continuous same-save route while running independent parties in
# separate processes. This also makes the report identify the failed starter.
UPSTREAM_CASES = (
    ("upstream", "tour"), ("upstream", "0", "1", "2"),
    ("upstream", "desert0", "desert1", "desert2"),
    ("upstream", "north0", "north1", "north2"),
)
VALLEY_CASES = tuple(
    ("valley", *party, *style)
    for party in ((), ("--starter=1",), ("--starter=2",))
    for style in ((), ("--plain",), ("--tactical",), ("--scout",), ("--stories",))
)
LONG_CASES = (
    *SIM_CASES, *UPSTREAM_CASES,
    ("voyage",), ("voyage", "alternate"), ("championship",),
    ("trials", "200", "--tactics"), ("pool", "capacity"), ("south", "--survey"),
    ("trials", "120"), ("large_save",), ("trials", "200", "--chain"), ("postgame", "--scenic"),
    *VALLEY_CASES,
)
LOG_NAMES = set(CASES + UI_CASES) | {"-".join(case) for case in LONG_CASES} | {
    "simulate", "upstream", "peer-host", "peer-guest", "network-host", "network-server", "network-guest",
}
# Only scratch outputs. A failed transaction's recovery files are NOT scratch.
OUTPUTS = {
    "godot.log", "peer-port.txt", "peer-host.json", "peer-guest.json",
    "network-port.txt", "network-code.txt", "network-stop.txt", "network-host.json",
    "network-guest.json", "network-results.jsonl", "network-resume.json",
    "expected.json", "notices.txt", "upgrade-index.json", "upgrade.exe", "game.exe", "game.pck",
    "game.tmp", "bundle.zip", "report.tmp", "receipt.tmp", "backup.tmp", "balance.json.tmp", "preview.csv.tmp",
} | {"godot-" + case + ".log" for case in LOG_NAMES} | {"sim-%d.json" % i for i in range(4)}
SAVE_CASES = "|".join(CASES + UI_CASES + ["package", "pointer", "hitboxes", "voyage", "upstream", "valley", "large_save", "almanac", "peers", "network"])
PROFILE = re.compile(r"profile/Godot/app_userdata/[^/]+/(?:shader_cache/.+\.cache|logs/godot[^/]*\.log)")
SUBDIR = re.compile(
    r"saves(?:/(?:storage|transfer|history)-\d+-\d+)?"
    r"|profile(?:/Godot(?:/app_userdata(?:/[^/]+(?:/(?:logs|shader_cache(?:/.*)?))?)?)?)?"
)
SAVE = re.compile(
    r"saves/(?:(?:storage|transfer|history)-\d+-\d+/windbell(?:1[4-9]|2[01])|(?:" + SAVE_CASES + r")-\d+-\d+)"
    r"\.json(?:\.legacy|\.league|\.online)?(?:\.slot[1-3]|\.checkpoint[1-3])?(?:\.bak)?(?:\.tmp)?"
)


def sha256(source):
    digest = hashlib.sha256()
    with contextlib.ExitStack() as stack:
        stream = stack.enter_context(source.open("rb")) if isinstance(source, Path) else source
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def plain(path):
    """Fail closed on Windows junctions, mount points and (even broken) symlinks."""
    try:
        info = path.lstat()
    except FileNotFoundError:
        return None
    if stat.S_ISLNK(info.st_mode) or getattr(info, "st_file_attributes", 0) & 0x400:
        raise ValueError("Refusing link or reparse point: " + str(path))
    return info


def directory(root, *parts, create=True):
    path = root
    if not plain(root) or not root.is_dir():
        raise ValueError("Invalid project directory: " + str(root))
    for part in parts:
        if part in ("", ".", "..") or any(c in part for c in "/\\:"):
            raise ValueError("Invalid directory component")
        path = path / part
        info = plain(path)
        if info is None:
            if not create:
                return None
            path.mkdir(exist_ok=True)
            info = plain(path)
            if part == "local-archive" and info and stat.S_ISDIR(info.st_mode):
                guard = path / ".gdignore"
                if not regular(guard):
                    guard.touch(exist_ok=False)
        if not info or not stat.S_ISDIR(info.st_mode):
            raise ValueError("Not a plain directory: " + str(path))
    return path


def regular(path):
    info = plain(path)
    if info is None:
        return False
    if not stat.S_ISREG(info.st_mode) or info.st_nlink != 1:
        raise ValueError("Not a regular, single-link file: " + str(path))
    return True


def lock(stream):
    """The kernel releases the lease if the parent is killed."""
    stream.seek(0)
    if os.name == "nt":
        import msvcrt
        msvcrt.locking(stream.fileno(), msvcrt.LK_NBLCK, 1)
    else:
        import fcntl
        fcntl.flock(stream, fcntl.LOCK_EX | fcntl.LOCK_NB)


def signature(folder):
    return ("Windbell workspace v1\n" + folder.name + "\n").encode("ascii")


def scratch_entries(folder):
    # Collect first. Do not follow links and do not delete anything in a
    # directory with unexpected content, including a user's files.
    files, dirs = [], []
    pending = [folder]
    while pending:
        parent = pending.pop()
        for path in parent.iterdir():
            rel = path.relative_to(folder).as_posix()
            info = plain(path)
            if info is None:
                continue
            if stat.S_ISDIR(info.st_mode):
                if not SUBDIR.fullmatch(rel):
                    raise ValueError("Unknown subdirectory: " + rel)
                pending.append(path)
                dirs.append(path)
            elif stat.S_ISREG(info.st_mode) and info.st_nlink == 1:
                if rel == MARKER:
                    continue
                if rel not in OUTPUTS and not PROFILE.fullmatch(rel) and not SAVE.fullmatch(rel):
                    raise ValueError("Unknown file: " + rel)
                files.append(path)
            else:
                raise ValueError("Unexpected filesystem entry: " + rel)
    return files, list(reversed(dirs))


def discard(root, folder, lease, dry_run=False):
    """Only the named run under this checkout's tests/.runs can be removed."""
    try:
        base = directory(root, "tests", ".runs", create=False)
        if not base or folder.parent != base or not RUN.fullmatch(folder.name):
            raise ValueError("Invalid run location")
        if not directory(base, folder.name, create=False):
            raise ValueError("Missing run directory")
        marker = folder / MARKER
        if not regular(marker) or not os.path.samestat(os.fstat(lease.fileno()), marker.stat()):
            raise ValueError("Missing or replaced owner marker")
        lease.seek(0)
        if lease.read(128) != signature(folder):
            raise ValueError("Unrecognized owner marker")
        files, dirs = scratch_entries(folder)
        size = sum(path.stat().st_size for path in files)
        if not dry_run:
            for path in files:
                path.unlink()
            for path in dirs:
                path.rmdir()
    finally:
        lease.close()
    if not dry_run:
        marker.unlink()
        folder.rmdir()
    return size


def sweep(root, dry_run=False):
    """Only abandoned, marked sessions. Never sweep Play or local-archive."""
    base = directory(root, "tests", ".runs", create=False)
    if not base:
        return 0
    count = 0
    for path in list(base.iterdir()):
        if not RUN.fullmatch(path.name):
            continue
        try:
            if not directory(base, path.name, create=False):
                continue
            marker = path / MARKER
            if not regular(marker) or time.time() - marker.stat().st_mtime < DAY:
                continue
            with marker.open("r+b") as lease:
                lock(lease)
                size = discard(root, path, lease, dry_run)
            print("WOULD CLEAN" if dry_run else "CLEANED", path.name, size, "bytes")
            count += 1
        except (ValueError, OSError) as error:
            print("KEEP", path.name, error)
    return count


@contextlib.contextmanager
def workspace(root):
    sweep(root)
    base = directory(root, "tests", ".runs")
    folder = base / ("wb-" + uuid.uuid4().hex)
    folder.mkdir()
    with (folder / MARKER).open("x+b") as lease:
        lease.write(signature(folder))
        lease.flush()
        lock(lease)
        try:
            (folder / "saves").mkdir()
            (folder / "profile").mkdir()
            yield folder
        finally:
            try:
                amount = discard(root, folder, lease)
                print("CLEAN 本次临时工作区已清理，回收 %s 字节" % format(amount, ","))
            except (OSError, ValueError) as error:
                print("KEEP 保留工作区以供检查", folder, error)
