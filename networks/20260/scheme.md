# Network 20260: leanXMSS-160

| Item | Value |
|---|---|
| Chain id | 20260 |
| Block 0 hash | `0x5c29c24627cd7957f6d75e3fd5b5d567988b462c22dbb412af9af2aa894f8a66` |
| Genesis | [`genesis.json`](genesis.json) |
| Bootnode | [`bootnodes.txt`](bootnodes.txt) |
| RPC | [`rpc.txt`](rpc.txt) (read-only use; send your transactions through your own node) |
| Faucet address | `0x1b86cc29007a06192ceafce4bc2654998f21f5ce` (key held by the owner) |
| Consensus | XDPoS. V1 from block 0, V2 from block 900. Period 2 s, epoch 900, gap 450 |
| Masternodes | 4 (the key rows below) |
| Started | 2026-12-25 (UTC), new keys and genesis |

## Signature

| Item | Value |
|---|---|
| Pair (genesis `config.xonePqProfileLab.pair`) | `ecdsa+leanxmss160` |
| Scheme | leanXMSS-160, stateful hash-based (leanVM / leanSig) |
| Context (reference) | `leanXMSS:h32w4T160` |
| Public key | 40 B |
| Hash-based signature | 2,264 B |
| Hybrid signature | ECDSA (65 B), then the leanXMSS-160 signature (2,264 B) = **2,329 B** |
| Where | header `validator` field (seal) from block 900; each signature in the QC (votes) and the TC (timeouts) |
| Rule | both halves must verify |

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

`leafRule` = `{"kind": "fixed", "originRound": 1, "stride": 3}`. Every validator uses the same leaf in a round:

`leaf = (round - originRound) * stride + 1 + slot`, with slot vote = 0, timeout = 1, seal = 2.

A signature on any other leaf is invalid. With the key range below, the last round that can be signed is **1,400,000** (about 32 days at 2 s if no round times out). The owner renews the keys before that.

## Masternode keys (genesis `config.xonePqProfileLab.keys`)

Each row holds the masternode address, its leaf range, its leanXMSS-160 public key and a proof of possession (`pop`, signed on leaf 0).

| # | Address | Leaves |
|---|---|---|
| 1 | `0x8425321db7c2950e60c523ec219363f61c7e8957` | 1 to 4,200,000 |
| 2 | `0xcc758d3791f98ed4e471560c53d5d5843072d5b9` | 1 to 4,200,000 |
| 3 | `0x5a5795d02303fdca144154aaecbf967335a3d7e7` | 1 to 4,200,000 |
| 4 | `0xae535577395d89911176bfba46da73c472863d04` | 1 to 4,200,000 |

Other fields of the profile row: `timeoutForm` = `roundOnly`, `switchCommittee` = `headView`, `rosterCheck` = `setOnly`, `missingInputs` = `pendingNotCounted`.

## Reach

The RPC is public. The bootnode is on the owner's Tailscale network (`100.76.192.104`). To get access and join, follow [`../JOIN.md`](../JOIN.md).
