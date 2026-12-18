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

## Test funds (txdc)

The network owner holds a funder account on each network (put in the genesis `alloc`). Anyone who syncs a network can get test XDC (txdc) from it and send real transactions.

1. **Make your accounts.**
   - 20252, 20260: an ECDSA account (any wallet or `cast wallet new`).
   - 20258: an SLH-DSA-128s post-quantum account (type `0x50`), made with your build.
   - 20254: a leanSPHINCS frame account, made with your build.
2. **Ask for funds.** Open an issue in this repository named `Funds: <your name>`, with one address for each network. Never send a secret key.
3. **The owner sends txdc** (default 1,000 txdc per address per network) and replies with the transaction hashes.
4. **Check that you received it** on your own node: `eth_getBalance <address> latest` must show the amount, and the funding block must be imported and verified by your node.

Record each funding in the table below.

| Date | Network | Recipient address | Amount (txdc) | Tx hash |
|---|---|---|---|---|
| | | | | |

The funder key stays with the owner. Test funds have no value.

## Changes

Each restart or genesis change goes in `CHANGELOG.md`, with the date and the new block 0 hash.
