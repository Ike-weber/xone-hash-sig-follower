# Network 20252: leanXMSS-144

| Item | Value |
|---|---|
| Chain id | 20252 |
| Block 0 hash | `0xed2db68530c6db49c686b08d08acb14247dd10209add7eb7a52cb6d4aa99f7d2` |
| Genesis | [`genesis.json`](genesis.json) |
| Bootnode | [`bootnodes.txt`](bootnodes.txt) |
| RPC | [`rpc.txt`](rpc.txt) (read-only use; send your transactions through your own node) |
| Faucet address | `0x87642f6a385263e072863106ab5d28b7d2dfe341` (key held by the owner) |
| Consensus | XDPoS. V1 from block 0, V2 from block 900. Period 2 s, epoch 900, gap 450 |
| Masternodes | 4 (the key rows below) |
| Started | 2026-12-25 (UTC), new keys and genesis |

## Signature

| Item | Value |
|---|---|
| Pair (genesis `config.xonePqProfileLab.pair`) | `ecdsa+leanxmss` |
| Scheme | leanXMSS-144, stateful hash-based (leanVM / leanSig) |
| Context (reference) | `leanXMSS:n18:h32:w4v72T147` |
| Public key | 36 B |
| Hash-based signature | 1,894 B |
| Hybrid signature | ECDSA (65 B), then the leanXMSS-144 signature (1,894 B) = **1,959 B** |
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

Each row holds the masternode address, its leaf range, its leanXMSS-144 public key and a proof of possession (`pop`, signed on leaf 0).

| # | Address | Leaves |
|---|---|---|
| 1 | `0x68964d97d0889699a46b41b684d8a4a65a3d3ae4` | 1 to 4,200,000 |
| 2 | `0x1287e882d842907c57acea5be70e3e0f79b458fa` | 1 to 4,200,000 |
| 3 | `0xf0388ff68ee078d64a324581bc56db72135a69af` | 1 to 4,200,000 |
| 4 | `0x88ba17e30e08cb4ed4a460cbf94b589fe9499e3c` | 1 to 4,200,000 |

Other fields of the profile row: `timeoutForm` = `roundOnly`, `switchCommittee` = `headView`, `rosterCheck` = `setOnly`, `missingInputs` = `pendingNotCounted`.

## Reach

The RPC is public. The bootnode is on the owner's Tailscale network (`100.76.192.104`). To get access and join, follow [`../JOIN.md`](../JOIN.md).
