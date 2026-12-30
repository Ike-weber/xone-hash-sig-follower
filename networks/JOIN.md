# What you need to join

| Item | Where |
|---|---|
| Genesis and block 0 hash | `<id>/genesis.json`, `<id>/genesis-hash.txt` |
| Bootnode | `<id>/bootnodes.txt`. Its address is `127.0.0.1`: the p2p port is reached through [`p2p-tunnel.py`](p2p-tunnel.py), which must run while your node runs |
| Client | [xone-rs](https://github.com/xOneSH/xone-rs) with your own signature checks. Our nodes are built from commit `3b0d83e5ee6e5549d37948f1e050d91688883c49`. The unchanged public build cannot follow these networks |
| Public RPC | `<id>/rpc.txt` |
| Signature format | `<id>/scheme.md` |

Networks: 20252, 20254, 20258, 20260. You do not need an account or access from the owner.
