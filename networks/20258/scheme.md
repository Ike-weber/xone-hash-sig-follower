# Network 20258: SLH-DSA-SHA2-128s

| Item | Value |
|---|---|
| Chain id | 20258 |
| Block 0 hash | `0x35d94555a9bcf0fdf52cf8695d3c350d1f356bbef1f8044a680e984df6354d5b` |
| Genesis | [`genesis.json`](genesis.json) |
| Bootnode | [`bootnodes.txt`](bootnodes.txt) |
| RPC | [`rpc.txt`](rpc.txt) (read-only use; send your transactions through your own node) |
| Faucet address | `0x156f941bb7efae907248d99608b81fae31d79af4` (key held by the owner) |
| Consensus | XDPoS. V1 from block 0, V2 from block 900. Period 2 s, epoch 900, gap 450 |
| Hash-based signatures | from V2 round **20700** (genesis `config.xonePqProfileLab.activeFromRound`), about block 21600. Before it every V2 seal, vote and timeout is plain ECDSA (65 B) |
| Masternodes | 4 (the key rows below) |
| Started | 2026-12-30 (UTC), new keys and genesis |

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
| Where | header `validator` field (seal) of a block whose round is 20700 or later; each signature in a QC (votes) or TC (timeouts) whose own round is 20700 or later. The first hash-based block therefore still carries an ECDSA QC |
| Rule | both halves must verify. Stateless: no leaf rule, no leaf index |

## Signed message

Same as networks 20252 and 20260 (see [`../20252/scheme.md`](../20252/scheme.md)):

`msg36 = keccak256(preimage) (32 B) || 0x58 0x44 0x01 || kind code (1 B)`, kinds vote = 1, timeout = 2, seal = 3. The epoch and gap rules are the same too. The ECDSA half signs the first 32 bytes, the hash-based half all 36.

The SLH-DSA half is `slh_verify(pk, msg36, sig, ctx = kind tag)` (FIPS 205 Algorithm 24, pure SLH-DSA with context).

## Masternode keys (genesis `config.xonePqProfileLab.keys`)

Each row holds the masternode address, its SLH-DSA public key and a proof of possession (`pop`).

| # | Address | Public key |
|---|---|---|
| 1 | `0x0aa06363f622a628aea895f987e48f8351298dcf` | `0x4c35bd907621a70918ca28cba74ad9a53117ab9c8433993192bab1de38f39d6d` |
| 2 | `0x6a7999e6880476f10068d88a1caabb3c50d748ce` | `0x879bb59a89cb8fa95e573173e11d2dc14b0cb1b582d226823afc73a562a5ccde` |
| 3 | `0x2708d57ecdb795ac64a34848ec71e6d6a35a7f68` | `0x29783ad2b1b946249f32401a8fb8e160409cb1e2dda8bed503bacb35b0e86a22` |
| 4 | `0xec10ab9a0cd5a81fac16661a67d24b51001d9bc3` | `0x850cfc85fd5424467013be25c691f8c95049d6a69bcdf3a0d6a1fa5f67f8ebf6` |

Other fields of the profile row: `timeoutForm` = `roundOnly`, `switchCommittee` = `headView`, `rosterCheck` = `setOnly`, `missingInputs` = `pendingNotCounted`, `keysetVersion` = 1, `keysetHash` = `0x5cfd202a70f0eaf2c9df459fc57973b388e23640e0559c0785e3800bb0961d8d`.

## Transactions

Accounts are ECDSA on this run. Type `0x50` SLH-DSA account transactions are not active on 20258.

## Reach

The RPC and the p2p port are public. What you need to join: [`../JOIN.md`](../JOIN.md).
