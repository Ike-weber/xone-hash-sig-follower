# Network files

We fill this folder in Phase A. Until a network shows **live** here, do not start syncing it.

| Chain id | Scheme | Status | Genesis | Block 0 hash | Bootnodes | RPC | Activation blocks |
|---|---|---|---|---|---|---|---|
| 20252 | leanXMSS-144 | not started | `20252/genesis.json` | `20252/genesis-hash.txt` | `20252/bootnodes.txt` | _tbd_ | _tbd_ |
| 20254 | leanSPHINCS consensus + frames | not started | `20254/genesis.json` | `20254/genesis-hash.txt` | `20254/bootnodes.txt` | _tbd_ | _tbd_ |
| 20258 | SLH-DSA-128s seals, votes, timeouts + `0x50` | not started | `20258/genesis.json` | `20258/genesis-hash.txt` | `20258/bootnodes.txt` | _tbd_ | _tbd_ |
| 20260 | leanXMSS-160 | not started | `20260/genesis.json` | `20260/genesis-hash.txt` | `20260/bootnodes.txt` | _tbd_ | _tbd_ |

Every network uses only hash-based post-quantum signatures (no ML-DSA).

For each network, the folder `<id>/` holds:

- `genesis.json`: the exact genesis. Its block 0 hash must be equal to `genesis-hash.txt`.
- `genesis-hash.txt`: the block 0 hash.
- `bootnodes.txt`: one enode URL on each line.
- `rpc.txt`: the read RPC URL, to compare `hash` and `stateRoot`.
- `scheme.md`: the scheme parameters, the byte layout of the seal and of the vote, the signed message, and where the public keys are.

## Test account

_tbd in Phase A._ Its key is public. Use it for test transactions only.

## Changes

Each restart or genesis change goes in `CHANGELOG.md`, with the date and the new block 0 hash.
