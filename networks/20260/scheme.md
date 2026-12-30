# Network 20260: leanXMSS-160

| Item | Value |
|---|---|
| Chain id | 20260 |
| Block 0 hash | `0xe172b49e49dfc487df63ebe14cd9e7c05b54f3e0eea0ee4bf1c4de43793d5e36` |
| Genesis | [`genesis.json`](genesis.json) |
| Bootnode | [`bootnodes.txt`](bootnodes.txt) |
| RPC | [`rpc.txt`](rpc.txt) (read-only use; send your transactions through your own node) |
| Faucet address | `0x97bc502ced2d85f13f224aa29fdd7fc8a4f178a7` (key held by the owner) |
| Consensus | XDPoS. V1 from block 0, V2 from block 900. Period 2 s, epoch 900, gap 450 |
| Hash-based signatures | from V2 round **18900** (genesis `config.xonePqProfileLab.activeFromRound`), about block 19800. Before it every V2 seal, vote and timeout is plain ECDSA (65 B) |
| Masternodes | 4 (the key rows below) |
| Started | 2026-12-30 (UTC), new keys and genesis |

## Signature

| Item | Value |
|---|---|
| Pair (genesis `config.xonePqProfileLab.pair`) | `ecdsa+leanxmss160` |
| Scheme | leanXMSS-160, stateful hash-based (leanVM / leanSig) |
| Library used by the network | crate `lean_xmss` of [leanVM](https://github.com/leanEthereum/leanVM), 160-bit set of pull request 1182 |
| Context (reference) | `leanXMSS:h32w4T160` |
| Public key | 40 B |
| Hash-based signature | 2,264 B |
| Hybrid signature | ECDSA (65 B), then the leanXMSS-160 signature (2,264 B) = **2,329 B** |
| Where | header `validator` field (seal) of a block whose round is 18900 or later; each signature in a QC (votes) or TC (timeouts) whose own round is 18900 or later. The first hash-based block therefore still carries an ECDSA QC |
| Rule | both halves must verify |

## Signed message

`msg36 = keccak256(preimage) (32 B) || 0x58 0x44 0x01 ("X", "D", version 1) || kind code (1 B)`

- The ECDSA half signs the first 32 bytes of `msg36` (the keccak256 digest).
- The leanXMSS-160 half signs 40 bytes: `msg36`, then four zero bytes.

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
| payload: vote = `keccak256(rlp([block hash, round, block number]))` of the voted block; seal = `keccak256` of the header RLP without the `validator` field; timeout = 32 zero bytes | 32 B |

**Epoch and gap.** Both come from the round of the message itself (a vote uses the round of the block it votes for):

- `epoch = 1 + floor(round / 900)`
- `gap = B - (B mod 900) - 450`, where `B` is the number of the first block of that epoch. It is the `gapNumber` of a QC for a block of the same epoch.

## Leaf rule (stateful key)

`leafRule` = `{"kind": "fixed", "originRound": 18900, "stride": 3}`. Every validator uses the same leaf in a round:

`leaf = (round - originRound) * stride + 1 + slot`, with slot vote = 0, timeout = 1, seal = 2.

A signature on any other leaf is invalid. With the key range below, the last round that can be signed is **1,418,899** (about 32 days at 2 s if no round times out). The owner renews the keys before that.

## Masternode keys (genesis `config.xonePqProfileLab.keys`)

Each row holds the masternode address, its leaf range, its leanXMSS-160 public key and a proof of possession (`pop`, signed on leaf 0).

| # | Address | Leaves |
|---|---|---|
| 1 | `0x8b5c1ccc2df1aa32474bd5b8796a48540c5ccb83` | 1 to 4,200,000 |
| 2 | `0xbee3fb7018aa977f9dda88dc3462b44da959ab67` | 1 to 4,200,000 |
| 3 | `0xb13e4b0a4dc587916b912cd2e4c7f621e4c38e0d` | 1 to 4,200,000 |
| 4 | `0x0748e9f4047dddc0b142eef06740211d90eb6a88` | 1 to 4,200,000 |

Other fields of the profile row: `timeoutForm` = `roundOnly`, `switchCommittee` = `headView`, `rosterCheck` = `setOnly`, `missingInputs` = `pendingNotCounted`.

## Reach

The RPC and the p2p port are public. What you need to join: [`../JOIN.md`](../JOIN.md).
