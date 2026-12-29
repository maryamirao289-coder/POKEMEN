"""Run the self-hosted kit from the last local ZIP against two packaged clients.

Run from the matching checkout after release.py bundle. Only the server
allowlist is unpacked. No Docker, public listener or real season is involved.
"""
import argparse
import json
import os
import socket
import subprocess
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from zipfile import ZipFile

import publish
import release
from local_host import listening


def unpack(root, stage):
    version = release.project_version(root)
    receipt = publish.read_receipt(root / "local-archive/reports/last-release.json")
    exe, bundle = (root / "Play" / name for name in publish.names(version))
    if (receipt.get("version") != version or not release.regular(exe)
            or not release.regular(bundle) or publish.sha256(exe) != receipt["exe"]
            or publish.sha256(bundle) != receipt["zip"]):
        raise ValueError("Run bundle first. Local release does not match its receipt.")
    hashes = publish.contents(bundle, publish.entries(root, version, exe, None))
    if hashes[exe.name] != receipt["exe"]:
        raise ValueError("Clients in Play and ZIP differ")
    for member, path in publish.server_files(root, version).items():
        if hashes[member] != publish.sha256(path):
            raise ValueError("Deployment kit differs from checkout: " + member)
    with ZipFile(bundle) as archive:
        for name in publish.SERVER20:
            target = stage / name
            target.parent.mkdir(exist_ok=True, parents=True)
            target.write_bytes(archive.read("windbell-server/" + name))
    print("PASS deployment kit, receipt, ZIP members and Windows client", flush=True)
    return exe


def check(runner, stage, exe):
    db = json.loads((stage / "data/balance.json").read_text(encoding="utf-8"))
    season = db["ladder_rules"][0]["season"]
    port = db["relay"][0]["port"]
    ledger = stage / "rank" / ("season-%d.jsonl" % season)
    ledger.parent.mkdir()
    home = str(runner.folder / "profile")
    env = dict(os.environ, APPDATA=home, LOCALAPPDATA=home, XDG_DATA_HOME=home,
               XDG_CONFIG_HOME=home, XDG_CACHE_HOME=home, WINDBELL_BEHIND_PROXY="",
               WINDBELL_RANK_DIR=str(ledger.parent))

    def run(*args):
        command = [runner.engine, "--headless", "--path", stage, "--log-file",
                   stage / "godot.log", "--quit-after", "4200", "--script",
                   "server/headless.gd", "--", *args]
        result = subprocess.run(command, cwd=stage, env=env, stdin=subprocess.DEVNULL,
                                stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                encoding="utf-8", errors="replace", timeout=300,
                                creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
        if result.returncode or "ERROR:" in result.stdout:
            raise RuntimeError(result.stdout[-1200:])
        return result.stdout.splitlines()

    if "CURRENT " + ledger.name not in run("--season-file"):
        raise RuntimeError("Season discovery failed")
    with socket.socket() as guard:
        guard.bind(("127.0.0.1", port))
    # subprocess.run continuously drains the Windows console pipe. Polling
    # Popen with an unread pipe can block the engine before it opens the port.
    with ThreadPoolExecutor(max_workers=1) as pool:
        server = pool.submit(run)
        deadline = time.monotonic() + 60
        while not ledger.is_file() and not server.done() and time.monotonic() < deadline:
            time.sleep(0.05)
        if server.done():
            raise RuntimeError("Server exited early: " + str(server.result()[-5:]))
        if not ledger.is_file() or ledger.stat().st_size or not listening(port):
            raise RuntimeError("Test season was not opened")
        print("PASS self-hosted server listening on loopback", port, flush=True)
        (runner.folder / "network-port.txt").write_text(str(port), encoding="ascii")
        runner.network_players(exe)
        # Stop naturally via --quit-after, then reopen the ledger in another
        # process. Never terminate a system process based on a port or name.
        message = "Windbell arena ready on %d (loopback), season %d" % (port, season)
        if message not in server.result() or listening(port):
            raise RuntimeError("Check the self-hosted server lifecycle")
    expected = "Verified season %d: 1 matches, 2 players" % season
    if len(ledger.read_bytes().splitlines()) != 1 or expected not in run("--verify-ledger", ledger):
        raise RuntimeError("Only the ranked match should be recorded")
    print("PASS self-hosted server shutdown and fresh ledger read, one ranked match, two players")


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--godot", default="godot")
    opts = cli.parse_args()
    with publish.release_lock(release.ROOT), release.workspace(release.ROOT) as work:
        tests = release.Runner(release.ROOT, work, release.arguments(["check"]))
        tests.engine = release.engine_path(opts.godot)
        with tempfile.TemporaryDirectory(dir=work, prefix="server-") as folder:
            deployment = Path(folder)
            check(tests, deployment, unpack(release.ROOT, deployment))
