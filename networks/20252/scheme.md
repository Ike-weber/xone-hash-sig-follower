# Network 20252: leanXMSS-144

| Item | Value |
|---|---|
| Chain id | 20252 |
| Block 0 hash | `0xdcc86f7cbd7a6f1531aba9563b05a273b76040df6d955bfb4fa877bb1c1cd9b2` |
| Genesis | [`genesis.json`](genesis.json) |
| Bootnode | [`bootnodes.txt`](bootnodes.txt) |
| RPC | [`rpc.txt`](rpc.txt) (read-only use; send your transactions through your own node) |
| Faucet address | `0x3cc855244455fcc4314ec701c3788d9295cce6c9` (key held by the owner) |
| Consensus | XDPoS. V1 from block 0, V2 from block 900, hash-based signatures later (see below). Period 2 s, epoch 900, gap 450 |
| Masternodes | 4 (the key rows below) |
| Started | 2026-12-24 (UTC) |

## Signature

| Item | Value |
|---|---|
| Pair (genesis `config.xonePqProfileLab.pair`) | `ecdsa+leanxmss` |
| Scheme | leanXMSS-144, stateful hash-based (leanVM / leanSig) |
| Context (reference) | `leanXMSS:n18:h32:w4v72T147` |
| Public key | 36 B |
| Hash-based signature | 1,894 B |
| Hybrid signature | ECDSA (65 B), then the leanXMSS-144 signature (1,894 B) = **1,959 B** |
| Where | header `validator` field (seal), each signature in the QC (votes) and in the TC (timeouts), **from the start round on** (see "Start of the hash-based signatures") |
| Rule | both halves must verify |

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

`msg36 = keccak256(preimage) (32 B) || 0x58 0x44 0x01 ("X", "D", version 1) || kind code (1 B)`

Kind codes: vote = 1, timeout = 2, seal = 3. Code 4 is the proof of possession, never a consensus kind.

`preimage`, fixed big-endian layout:

| Field | Size |
|---|---|
| tag length | 1 B |
| tag | `xone-pq/v1/vote`, `xone-pq/v1/timeout` or `xone-pq/v1/seal` |
| kind code | 1 B |
| chain id | 8 B |
| genesis hash | 32 B |
| fork id (`forkId` = 1) | 4 B |
| profile id (`profileId` = 1) | 4 B |
| epoch | 8 B |
| round | 8 B |
| gap | 8 B |
| key-set version (`keysetVersion` = 1) | 4 B |
| key-set hash (`keysetHash`) | 32 B |
| payload: vote = hash of the block info; seal = hash of the sealed header; timeout = 32 zero bytes | 32 B |

## Leaf rule (stateful key)

`leafRule` = `{"kind": "fixed", "originRound": 17100, "stride": 3}`. Every validator uses the same leaf in a round:

`leaf = (round - originRound) * stride + 1 + slot`, with slot vote = 0, timeout = 1, seal = 2.

A signature on any other leaf is invalid. With the key range below, the last round that can be signed is **1,417,099** (about 32 days at 2 s if no round times out). The owner renews the keys before that.

## Masternode keys (genesis `config.xonePqProfileLab.keys`)

Each row holds the masternode address, its leaf range, its leanXMSS-144 public key and a proof of possession (`pop`, signed on leaf 0).

| # | Address | Leaves |
|---|---|---|
| 1 | `0x19b7f1acc6d74586b0a8766a801e6ca148a1ab96` | 1 to 4,200,000 |
| 2 | `0x43908d77822befa1db9261a9af6e063aba595494` | 1 to 4,200,000 |
| 3 | `0xbab30e26db44e307616ba08df2865417a6197fbf` | 1 to 4,200,000 |
| 4 | `0xd9b8dd2fa8e5970330d67425dde44c8122b3849e` | 1 to 4,200,000 |

Other fields of the profile row: `timeoutForm` = `roundOnly`, `switchCommittee` = `headView`, `rosterCheck` = `setOnly`, `missingInputs` = `pendingNotCounted`.

## Reach

Bootnode and RPC: see [`bootnodes.txt`](bootnodes.txt) and [`rpc.txt`](rpc.txt).
