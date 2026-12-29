"""Run the game's existing network/restart suite over loopback WSS.

The test CA and TLS listener live for one run only. Nothing is installed
in the system trust store. No external hostname or port is accepted.
"""
import argparse
import asyncio
from pathlib import Path
import shutil
import ssl
import subprocess
import tempfile

import release

HOST = "127.0.0.1"


def local_tls(folder):
    executable = shutil.which("openssl")
    if not executable:
        raise RuntimeError("OpenSSL is needed for the optional WSS check")
    folder = Path(folder)
    cert = folder / "localhost.crt"
    key = folder / "localhost.key"
    config = folder / "local.cnf"
    config.write_text("""[req]
prompt=no
distinguished_name=dn
x509_extensions=server
[dn]
CN=localhost
[server]
subjectAltName=IP:127.0.0.1,DNS:localhost
extendedKeyUsage=serverAuth
basicConstraints=critical,CA:TRUE
""", encoding="ascii")
    subprocess.run([executable, "req", "-x509", "-newkey", "rsa:2048", "-nodes",
                    "-days", "1", "-sha256", "-config", config, "-keyout", key,
                    "-out", cert], check=True, cwd=folder, stdout=subprocess.PIPE,
                   stderr=subprocess.PIPE, timeout=45,
                   creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
    context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    context.load_cert_chain(cert, key)
    return context, cert


async def pipe(reader, writer):
    while data := await reader.read(65536):
        writer.write(data)
        await writer.drain()


async def check(runner, package, context, cert):
    upgrades = []
    failures = []
    active = set()

    async def relay(client, downstream):
        # The clients wait for this file before opening their first connection.
        worker = asyncio.current_task()
        active.add(worker)
        upstream = None
        tasks = []
        try:
            tls = downstream.get_extra_info("ssl_object")
            port = int((runner.folder / "network-port.txt").read_text(encoding="ascii"))
            request = await asyncio.wait_for(client.readuntil(b"\r\n\r\n"), 10)
            if not tls or not request.startswith(b"GET /arena HTTP/1.1\r\n"):
                raise ValueError("Unexpected local arena request")
            server, upstream = await asyncio.open_connection(HOST, port)
            upstream.write(request)
            await upstream.drain()
            response = await asyncio.wait_for(server.readuntil(b"\r\n\r\n"), 10)
            if not response.startswith(b"HTTP/1.1 101 "):
                raise ValueError("Missing WebSocket upgrade")
            downstream.write(response)
            await downstream.drain()
            upgrades.append(tls.version())
            tasks = [asyncio.create_task(pipe(client, upstream)),
                     asyncio.create_task(pipe(server, downstream))]
            await asyncio.wait(tasks, return_when=asyncio.FIRST_COMPLETED)
        except (ConnectionError, asyncio.IncompleteReadError, ssl.SSLError):
            # The network scenario intentionally evicts both peers mid-turn.
            pass
        except Exception as error:
            failures.append(str(error))
        finally:
            for task in tasks:
                task.cancel()
            if tasks:
                await asyncio.gather(*tasks, return_exceptions=True)
            downstream.close()
            if upstream:
                upstream.close()
            active.discard(worker)

    listener = await asyncio.start_server(relay, HOST, 0, ssl=context)
    async with listener:
        url = "wss://%s:%d/arena" % (HOST, listener.sockets[0].getsockname()[1])
        await asyncio.get_running_loop().run_in_executor(
            None, runner.network_check, package, lambda _: [url, str(cert)])
    if active:
        await asyncio.wait_for(asyncio.gather(*active), 10)
    if failures:
        raise RuntimeError(failures[0])
    # First pair, replacement guest, two clients rejoining after the forced drop.
    if len(upgrades) < 5 or sum("tls=true" in line for line in runner.lines) != 2:
        raise RuntimeError("Missing authenticated TLS connections or client results")
    print("PASS WSS", len(upgrades), "upgrades", sorted(set(upgrades)),
          "friend, quick, ranked, process restart and simultaneous reconnect")


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--godot", default="godot")
    cli.add_argument("--package", type=Path, help="trusted local Windbell Windows executable")
    opts = cli.parse_args()
    bundle = opts.package.resolve(strict=True) if opts.package else None
    with release.workspace(release.ROOT) as scratch:
        runner = release.Runner(release.ROOT, scratch, release.arguments(["check"]))
        runner.engine = release.engine_path(opts.godot)
        with tempfile.TemporaryDirectory(dir=scratch, prefix="tls-") as private:
            asyncio.run(check(runner, bundle, *local_tls(private)))
