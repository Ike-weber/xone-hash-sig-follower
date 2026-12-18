# Network 20258: SLH-DSA-SHA2-128s

| Item | Value |
|---|---|
| Chain id | 20258 |
| Block 0 hash | `0xe0453965269d0a25f78e1807e53f583a936db1fd9a87974ee788855e04a43442` |
| Genesis | [`genesis.json`](genesis.json) |
| Bootnode | [`bootnodes.txt`](bootnodes.txt) |
| RPC | [`rpc.txt`](rpc.txt) (read-only use; send your transactions through your own node) |
| Faucet address | `0x216A43534A26A177574CAb8d325ADaEf4b1CCbC9` (key held by the owner) |
| Consensus | XDPoS. V1 from block 0, V2 from block 900. Period 2 s, epoch 900, gap 450 |
| Masternodes | 4 (the key rows below) |
| Started | 2026-12-19 (UTC) |

## Signature

| Item | Value |
|---|---|
| Pair (genesis `config.xonePqProfileLab.pair`) | `ecdsa+slhdsa128s` |
| Scheme | SLH-DSA-SHA2-128s, NIST FIPS 205, stateless hash-based (algorithm id `0x0004`) |
| Library used by the network | `fips205 =0.5.0`, pure FIPS 205 (not pre-hash), hedged signing |
| Context string | the kind's tag: `xone-pq/v1/vote`, `xone-pq/v1/timeout`, `xone-pq/v1/seal` |
| Public key | 32 B (`PK.seed ‖ PK.root`) |
| Hash-based signature | 7,856 B |
| Hybrid signature | ECDSA (65 B), then the SLH-DSA signature (7,856 B) = **7,921 B** |
| Where | header `validator` field (seal) from block 900; each signature in the QC (votes) and the TC (timeouts) |
| Rule | both halves must verify. Stateless: no leaf rule, no leaf index |

## Signed message (both halves sign the same 36 bytes)

Same as networks 20252 and 20260 (see [`../20252/scheme.md`](../20252/scheme.md)):

`msg36 = keccak256(preimage) (32 B) || 0x58 0x44 0x01 || kind code (1 B)`, kinds vote = 1, timeout = 2, seal = 3.

The SLH-DSA half is `slh_verify(pk, msg36, sig, ctx = kind tag)` (FIPS 205 Algorithm 24, pure SLH-DSA with context).

## Masternode keys (genesis `config.xonePqProfileLab.keys`)

Each row holds the masternode address, its SLH-DSA public key and a proof of possession (`pop`).

| # | Address | Public key |
|---|---|---|
| 1 | `0x5f4f2472c602206960d90fedab6f60a6a5666b49` | `0x5d02446754b0ff2362a13d540440e7146eaca7c234825f80b7f24b6e7168e95c` |
| 2 | `0xc698196e48ab349e1b36ff22cdda96f113715bc6` | `0x74b285270cdfa6f76cd641aab20fecab592e7c34d762fad8c3f57e98ccc4fa12` |
| 3 | `0x902374c87be89c8b76660b50f74ac3b7402bc0b0` | `0x809a2bdf27f8e7f29022b5c45f42ca7e178a5694eedc98fe2f46fc1d2a545a91` |
| 4 | `0xaefa0af63a46220f249cf4c6b5f4f66f67854708` | `0xd9b3fa4347d8b54fc5ab6a688e5269d9e846337c65fb9579c4ddbce7dc66b39c` |

Other fields of the profile row: `timeoutForm` = `roundOnly`, `switchCommittee` = `headView`, `rosterCheck` = `setOnly`, `missingInputs` = `pendingNotCounted`, `keysetVersion` = 1, `keysetHash` = `0x5f3c091420ae6492933b2402d22b2cc721b0cc234bfb9b90472d1c5e4ce9397a`.

## Transactions

Accounts are ECDSA on this run. Type `0x50` SLH-DSA account transactions (SPEC.md) are not active on 20258 yet; the owner will add them in a later genesis.

## Reach

The bootnode and the RPC are on the owner's Tailscale network (`100.74.163.19`). Ask the owner for access.
