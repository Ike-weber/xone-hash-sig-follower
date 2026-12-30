# Network files

The network owner fills this folder. The specification of each network is in [`SPEC.md`](SPEC.md). Until a network shows **live** here, do not start syncing it.

What you need to join: [`JOIN.md`](JOIN.md). The networks restarted on 30 December 2026 with new keys and a new genesis: delete any datadir from before that date, and rebuild with the current patch.

**Hash-based signatures start later, not at block 900.** Each chain first runs on plain ECDSA. At the round in its genesis file (`activeFromRound`) every seal, vote and timeout changes to ECDSA + the hash-based signature. Your node must handle both sides of that change.

20252, 20258 and 20260 made no blocks for a time on 30 December (at block 759) because the host disk was full. They continued on the same chain, so no reset is needed.

| Chain id | Scheme | Status | Genesis | Block 0 hash | Bootnodes | RPC | Activation blocks |
|---|---|---|---|---|---|---|---|
| 20252 | leanXMSS-144 | **live** (restarted 30 December 2026) | [`20252/genesis.json`](20252/genesis.json) | `0xc104db29…4c12c` | [`20252/bootnodes.txt`](20252/bootnodes.txt) | [`20252/rpc.txt`](20252/rpc.txt) | V2 at 900 (ECDSA); hash-based from round 17100, about block 18000 ([`scheme.md`](20252/scheme.md)) |
| 20254 | leanSPHINCS seals, votes, timeouts + type `0x06` transactions | **live** (started 30 December 2026) | [`20254/genesis.json`](20254/genesis.json) | `0xee179bc2…fe687` | [`20254/bootnodes.txt`](20254/bootnodes.txt) | [`20254/rpc.txt`](20254/rpc.txt) | V2 at 900 (ECDSA); hash-based from round 22500, about block 23400; frames from 2026-12-30 08:18 UTC ([`scheme.md`](20254/scheme.md)) |
| 20258 | SLH-DSA-128s seals, votes, timeouts | **live** (restarted 30 December 2026) | [`20258/genesis.json`](20258/genesis.json) | `0x35d94555…54d5b` | [`20258/bootnodes.txt`](20258/bootnodes.txt) | [`20258/rpc.txt`](20258/rpc.txt) | V2 at 900 (ECDSA); hash-based from round 20700, about block 21600 ([`scheme.md`](20258/scheme.md)); `0x50` accounts not yet |
| 20260 | leanXMSS-160 | **live** (restarted 30 December 2026) | [`20260/genesis.json`](20260/genesis.json) | `0xe172b49e…d5e36` | [`20260/bootnodes.txt`](20260/bootnodes.txt) | [`20260/rpc.txt`](20260/rpc.txt) | V2 at 900 (ECDSA); hash-based from round 18900, about block 19800 ([`scheme.md`](20260/scheme.md)) |

Every network uses only hash-based post-quantum signatures (no ML-DSA).

For each network, the folder `<id>/` holds:

- `genesis.json`: the exact genesis. Its block 0 hash must be equal to `genesis-hash.txt`.
- `genesis-hash.txt`: the block 0 hash.
- `bootnodes.txt`: one enode URL on each line.
- `rpc.txt`: the read RPC URL, to compare `hash` and `stateRoot`. It is public. The bootnodes are public too, through the tunnel in [`JOIN.md`](JOIN.md).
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
