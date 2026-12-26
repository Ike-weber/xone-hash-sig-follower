# Network 20258: SLH-DSA-SHA2-128s

| Item | Value |
|---|---|
| Chain id | 20258 |
| Block 0 hash | `0x4745bb8b093867b297e7e0e429b993aa033cff1c459ed70f104738aeda945a3f` |
| Genesis | [`genesis.json`](genesis.json) |
| Bootnode | [`bootnodes.txt`](bootnodes.txt) |
| RPC | [`rpc.txt`](rpc.txt) (read-only use; send your transactions through your own node) |
| Faucet address | `0x273abed6e257d4108f9ee8391eb88489a7d4a54c` (key held by the owner) |
| Consensus | XDPoS. V1 from block 0, V2 from block 900. Period 2 s, epoch 900, gap 450 |
| Masternodes | 4 (the key rows below) |
| Started | 2026-12-25 (UTC), new keys and genesis |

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
| 1 | `0xf10a750484c6f2ceae0d2d7c34186028979dd0ea` | `0xb2453410fe39d813f4c49cb3c1af5bf9a9d1a499e8e88cdd0440966fdbc6335a` |
| 2 | `0x678a320a9f0d42cfc608086d056665568643171c` | `0xa16a1c3bc886b8562ad39d5e8f3290958eaad71dfeaced583f33a74d845919c7` |
| 3 | `0xcaa1d5242b84e1cce7954749f1844178d2b36c74` | `0x59ba68192260bb6f7fed93459e9620855e88f7abcabbb3797abc56cfbd9a5c98` |
| 4 | `0xd7776f5f944653a6dd93e54f59b34ed235b37a48` | `0x409ce8c591888acc07fdb4b5ba4568163380a59adbd7d55fa7a3446a482c66e8` |

Other fields of the profile row: `timeoutForm` = `roundOnly`, `switchCommittee` = `headView`, `rosterCheck` = `setOnly`, `missingInputs` = `pendingNotCounted`, `keysetVersion` = 1, `keysetHash` = `0x5cfd202a70f0eaf2c9df459fc57973b388e23640e0559c0785e3800bb0961d8d`.

## Transactions

Accounts are ECDSA on this run. Type `0x50` SLH-DSA account transactions (SPEC.md) are not active on 20258 yet; the owner will add them in a later genesis.

## Reach

The RPC is public. The bootnode is on the owner's Tailscale network (`100.76.192.104`). To get access and join, follow [`../JOIN.md`](../JOIN.md).
