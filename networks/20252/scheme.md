# Network 20252: leanXMSS-144

| Item | Value |
|---|---|
| Chain id | 20252 |
| Block 0 hash | `0xf664e7f02167df20ecd0f91051aa83d7cb01dd3f598cfff92001af0b73b57cf4` |
| Genesis | [`genesis.json`](genesis.json) |
| Bootnode | [`bootnodes.txt`](bootnodes.txt) |
| RPC | [`rpc.txt`](rpc.txt) (read-only use; send your transactions through your own node) |
| Faucet address | `0xBE6fE816F0cA534EbcC802BA05cAc8E8a3C4c89F` (key held by the owner) |
| Consensus | XDPoS. V1 from block 0, V2 from block 900. Period 2 s, epoch 900, gap 450 |
| Masternodes | 4 (the key rows below) |
| Started | 2026-12-19 (UTC) |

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
| 1 | `0xe6b2d6cad6b65d48b4d59b91e381b5ea24b6f997` | 1 to 4,200,000 |
| 2 | `0xb96abe10267226653612d4b55269a224af8070b1` | 1 to 4,200,000 |
| 3 | `0xbda15556c921d3493b09e4551e8310889f834fcf` | 1 to 4,200,000 |
| 4 | `0x93f0a8138393144addb73a110a53027479a136c5` | 1 to 4,200,000 |

Other fields of the profile row: `timeoutForm` = `roundOnly`, `switchCommittee` = `headView`, `rosterCheck` = `setOnly`, `missingInputs` = `pendingNotCounted`.

## Reach

The bootnode and the RPC are on the owner's Tailscale network (`100.74.163.19`). Ask the owner for access.
