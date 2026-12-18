# Network files

The network owner fills this folder. The specification of each network is in [`SPEC.md`](SPEC.md). Until a network shows **live** here, do not start syncing it.

| Chain id | Scheme | Status | Genesis | Block 0 hash | Bootnodes | RPC | Activation blocks |
|---|---|---|---|---|---|---|---|
| 20252 | leanXMSS-144 | **running** (hash-based from block 900, being verified) | [`20252/genesis.json`](20252/genesis.json) | `0xf664e7f0…57cf4` | [`20252/bootnodes.txt`](20252/bootnodes.txt) | [`20252/rpc.txt`](20252/rpc.txt) | V2 + signing at 900 ([`scheme.md`](20252/scheme.md)) |
| 20254 | leanSPHINCS consensus + frames | not started (the owner's xOne build has no leanSPHINCS consensus signature yet) | - | - | - | - | - |
| 20258 | SLH-DSA-128s seals, votes, timeouts | **running** (hash-based from block 900, being verified) | [`20258/genesis.json`](20258/genesis.json) | `0xe0453965…43442` | [`20258/bootnodes.txt`](20258/bootnodes.txt) | [`20258/rpc.txt`](20258/rpc.txt) | V2 + signing at 900 ([`scheme.md`](20258/scheme.md)); `0x50` accounts not yet |
| 20260 | leanXMSS-160 | **running** (hash-based from block 900, being verified) | [`20260/genesis.json`](20260/genesis.json) | `0xa4cae48c…45176` | [`20260/bootnodes.txt`](20260/bootnodes.txt) | [`20260/rpc.txt`](20260/rpc.txt) | V2 + signing at 900 ([`scheme.md`](20260/scheme.md)) |

Every network uses only hash-based post-quantum signatures (no ML-DSA).

For each network, the folder `<id>/` holds:

- `genesis.json`: the exact genesis. Its block 0 hash must be equal to `genesis-hash.txt`.
- `genesis-hash.txt`: the block 0 hash.
- `bootnodes.txt`: one enode URL on each line.
- `rpc.txt`: the read RPC URL, to compare `hash` and `stateRoot`.
- `scheme.md`: the scheme parameters, the byte layout of the seal and of the vote, the signed message, and where the public keys are.

## Test funds (txdc)

The network owner sends test XDC (txdc) from a faucet to anyone who syncs a network, so they can send real transactions.

1. **Make your own account on each network.** How to make it is part of the task.
2. **Ask for funds.** Open an issue in this repository named `Funds: <your name>`, with your address for each network. Never send a secret key.
3. **The owner sends txdc from the faucet** and replies with the transaction hashes.
4. **Check that you received it** on your own node: `eth_getBalance <address> latest` must show the amount, and the funding block must be imported and verified by your node.

Record each funding in the table below.

| Date | Network | Recipient address | Amount (txdc) | Tx hash |
|---|---|---|---|---|
| | | | | |

The faucet key stays with the owner. Test funds have no value.

## Changes

Each restart or genesis change goes in `CHANGELOG.md`, with the date and the new block 0 hash.
