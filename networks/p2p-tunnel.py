#!/usr/bin/env python3
"""Reach the bootnodes from anywhere: listens on 127.0.0.1 and carries the p2p traffic over TLS to the owner's host.
  p2p-tunnel.py [host:port]      keep it running while your node runs
Your node then uses the enode in networks/<id>/bootnodes.txt, whose address is 127.0.0.1. The node's own p2p
handshake still checks the bootnode's key, so the tunnel cannot pretend to be it. Needs Python 3.8+, nothing else."""
import asyncio, ssl, sys
HOST, _, PORT = (sys.argv[1] if len(sys.argv) > 1 else "xones-mac-mini.tail9b1caf.ts.net:10000").partition(":")
LOCAL = {20252: 35205, 20254: 39205, 20258: 37205, 20260: 36205}
async def pipe(r, w):
    try:
        while True:
            d = await r.read(65536)
            if not d: break
            w.write(d); await w.drain()
    except OSError: pass
    finally: w.close()
def handler(chain):
    async def handle(r, w):
        try:
            r2, w2 = await asyncio.wait_for(asyncio.open_connection(HOST, int(PORT), ssl=ssl.create_default_context(), server_hostname=HOST), 20)
            w2.write(b"%d\n" % chain); await w2.drain()
            await asyncio.gather(pipe(r, w2), pipe(r2, w))
        except (OSError, asyncio.TimeoutError) as e: print(chain, "tunnel:", repr(e), file=sys.stderr, flush=True)
        finally: w.close()
    return handle
async def main():
    servers = [await asyncio.start_server(handler(c), "127.0.0.1", p) for c, p in LOCAL.items()]
    print("tunnel ready:", ", ".join(f"{c} on 127.0.0.1:{p}" for c, p in LOCAL.items()), flush=True)
    await asyncio.gather(*(s.serve_forever() for s in servers))
try: asyncio.run(main())
except KeyboardInterrupt: pass
