# Network 20258: SLH-DSA-SHA2-128s

| Item | Value |
|---|---|
| Chain id | 20258 |
| Block 0 hash | `0x2975dfd8f7f4bee3eb9bc3e5b5d5c19d3d31a874ff5c1d7ad357f0196d4f584f` |
| Genesis | [`genesis.json`](genesis.json) |
| Bootnode | [`bootnodes.txt`](bootnodes.txt) |
| RPC | [`rpc.txt`](rpc.txt) (read-only use; send your transactions through your own node) |
| Faucet address | `0xc8f5039a2f1602fcc0b65a03a0191ce9e5e6b489` (key held by the owner) |
| Consensus | XDPoS. V1 from block 0, V2 from block 900, hash-based signatures later (see below). Period 2 s, epoch 900, gap 450 |
| Masternodes | 4 (the key rows below) |
| Started | 2026-12-24 (UTC) |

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
| Where | header `validator` field (seal), each signature in the QC (votes) and in the TC (timeouts), **from the start round on** (see "Start of the hash-based signatures") |
| Rule | both halves must verify. Stateless: no leaf rule, no leaf index |

## Start of the hash-based signatures

The chain does not start with them. It has three parts:

1. XDPoS V1, ECDSA.
2. XDPoS V2, ECDSA only: seals, votes and timeouts are 65 bytes, and the V1/V2 rules of an ordinary XDC chain apply.
3. XDPoS V2 with the hybrid signature above.

Part 3 starts at a **V2 round**, not at a block number: `config.xonePqProfileLab.activeFromRound` in the genesis. The round decides for each message by itself:

| Message | Round that decides |
|---|---|
| block seal | the round of the block |
| vote, and each signature of a QC | the round of the block that is voted for |
| timeout, and each signature of a TC | the round of the timeout |

So the first block with a hybrid seal still carries a QC with 65-byte signatures. Before the start only the 65-byte form is valid. From the start on only the hybrid form is valid. A node must refuse the other form on both sides.

A round that times out makes no block. The start block is therefore not a fixed number that this file can give you: find it on your own node and prove it (last ECDSA-only seal, first hybrid seal, first hybrid QC, with their block hashes).

## Signed message (both halves sign the same 36 bytes)

Same as networks 20252 and 20260 (see [`../20252/scheme.md`](../20252/scheme.md)):

`msg36 = keccak256(preimage) (32 B) || 0x58 0x44 0x01 || kind code (1 B)`, kinds vote = 1, timeout = 2, seal = 3.

The SLH-DSA half is `slh_verify(pk, msg36, sig, ctx = kind tag)` (FIPS 205 Algorithm 24, pure SLH-DSA with context).

## Masternode keys (genesis `config.xonePqProfileLab.keys`)

Each row holds the masternode address, its SLH-DSA public key and a proof of possession (`pop`).

| # | Address | Public key |
|---|---|---|
| 1 | `0xb643105d940316b556fe6877fe74f8b52ec6e314` | `0x11048f8f2784461d71ecc5ca821b8ca32b70e2dfbf25c5e250ed0672de2dddcb` |
| 2 | `0xc59b209dd1592072991337b55ce204eee2800946` | `0xd7d817d19a503c1b2671fe1cefad6a70682e3930af7d4f88d752ccdb5cc47889` |
| 3 | `0x60b71d8523cbb581abd81eff092dc4c5b2dac938` | `0x19714f4007925c8f2d39e6f7c82177794bf0c8e2e86efe106a3a48f39dca571a` |
| 4 | `0x44a102dfa95ba900d76773caaa7187adfcbaffa2` | `0x3264abf607349e8d5bcd2743b61ffdaaf1e49f53f4bbc0e3017ff122d5ae2545` |

Other fields of the profile row: `timeoutForm` = `roundOnly`, `switchCommittee` = `headView`, `rosterCheck` = `setOnly`, `missingInputs` = `pendingNotCounted`, `keysetVersion` = 1, `keysetHash` = `0xcae8274332063aa956956fffc8bb3dacec30089dca5deebea7f63ed9acb1f967`.

## Transactions

Accounts are ECDSA on this run. Type `0x50` SLH-DSA account transactions (SPEC.md) are not active on 20258 yet; the owner will add them in a later genesis.

## Reach

Bootnode and RPC: see [`bootnodes.txt`](bootnodes.txt) and [`rpc.txt`](rpc.txt).
