# Network specifications

The network owner runs these four networks. The assignee implements the same signatures in xOne (see [`../XONE.md`](../XONE.md)) and syncs her node to them.

Every network uses **only hash-based post-quantum signatures**. Each consensus signature is a hybrid: ECDSA (65 B) followed by the hash-based signature. Both parts must verify.

## Common parameters (all four networks)

| Parameter | Value |
|---|---|
| Consensus | XDPoS. V1 from block 0, V2 from block **900** |
| Block period | 2 s |
| Epoch | 900 blocks (gap 450) |
| Masternodes | 4 |
| Hash-based signing active from | the V2 round `activeFromRound` of each genesis, not block 900. Before it: ECDSA only |
| Signed messages | block seal, V2 vote, V2 timeout |
| Hybrid layout | `ECDSA (65 B) ‖ hash-based signature` in the header `validator` field (seal) and in each QC / TC signature (vote, timeout) |
| Signed digest | the same digest that ECDSA signs (seal hash, vote hash, timeout hash), with the scheme's context string |
| Masternode public keys | in the genesis, one row per masternode address with its hash-based public key |
| Forks | every fork up to Prague, from genesis or before block 900 |
| Fee rule | XDC (fees to the masternode owner) |
| Nodes to publish | 4 masternodes, 1 full-history follower (keeps every block from 0, serves the RPC) |
| p2p | bootnodes on an IP she can reach, port open (TCP and UDP) |
| RPC | read-only HTTP with `eth`, `net`, `web3`, `XDPoS` |
| Faucet | one funded account per network, owner holds the key |

## Network 20252: leanXMSS-144

| Parameter | Value |
|---|---|
| Scheme | leanXMSS, 144-bit profile, stateful hash-based |
| Context | `leanXMSS:n18:h32:w4v72T147` |
| Public key | 36 B |
| Signature | 1,894 B |
| Seal (`validator` field) | 65 + 1,894 = **1,959 B** |
| Used for | seals, votes, timeouts |
| Transactions | ECDSA accounts (value transfers) |
| Key size | leaves for the planned run: each round uses up to 3 leaves; 1,200,000 leaves ≈ 9 days at 2 s |

## Network 20260: leanXMSS-160

| Parameter | Value |
|---|---|
| Scheme | leanXMSS, 160-bit profile, stateful hash-based |
| Context | `leanXMSS:h32w4T160` |
| Public key | 40 B |
| Signature | 2,264 B |
| Seal (`validator` field) | 65 + 2,264 = **2,329 B** |
| Used for | seals, votes, timeouts |
| Transactions | ECDSA accounts (value transfers) |
| Key size | as 20252 |

## Network 20258: SLH-DSA-SHA2-128s

| Parameter | Value |
|---|---|
| Scheme | SLH-DSA-SHA2-128s, NIST FIPS 205, stateless hash-based (algorithm id `0x0004`) |
| Public key | 32 B |
| Signature | 7,856 B |
| Seal (`validator` field) | 65 + 7,856 = **7,921 B** |
| Used for | seals, votes, timeouts (no ML-DSA anywhere) |
| Transactions | type `0x50` post-quantum account transactions signed with SLH-DSA-SHA2-128s, from block 1,802 |

## Network 20254: leanSPHINCS

| Parameter | Value |
|---|---|
| Scheme | leanSPHINCS, stateless hash-based |
| Public key | 36 B |
| Signature | 5,646 B |
| Seal (`validator` field) | 65 + 5,646 = **5,711 B** |
| Used for | seals, votes, timeouts |
| Transactions | EIP-8141 type `0x06` frame transactions with a leanSPHINCS proof frame, verifier `0x81a3` (from `bogotaTime`, 2026-12-30 08:18 UTC; see [`20254/scheme.md`](20254/scheme.md)) |

## What the owner publishes for each network (`networks/<id>/`)

| File | Content |
|---|---|
| `genesis.json` | the exact genesis, with the masternode public-key rows and the activation blocks |
| `genesis-hash.txt` | block 0 hash |
| `bootnodes.txt` | one enode URL per line |
| `rpc.txt` | the read RPC URL |
| `scheme.md` | the byte layout of the seal, vote and timeout signature; the exact signed digest and context; where the public keys are in the genesis; any value that differs from this file |

## Ready check (before marking a network live)

- The head grows every 2 s and all 4 masternodes seal blocks.
- From the round `activeFromRound` of the genesis, every seal, vote and timeout carries the hybrid signature with the sizes above. Before it, V2 blocks carry ECDSA.
- The full-history follower syncs from block 0 to the tip.
- The faucet sends a transfer, and the receipt shows `status` `0x1`.
- The files above are in `networks/<id>/`, and the row in [`README.md`](README.md) says **live**.
