# Network 20254: leanSPHINCS

| Item | Value |
|---|---|
| Chain id | 20254 |
| Block 0 hash | `0xee179bc2e76b3816c9a946e44f2b128cbf2b90bc95702068ef688e076b8fe687` |
| Genesis | [`genesis.json`](genesis.json) |
| Bootnode | [`bootnodes.txt`](bootnodes.txt) |
| RPC | [`rpc.txt`](rpc.txt) (read-only use; send your transactions through your own node) |
| Faucet address | `0x2ba42ad5d426c2e84b7b57f4b07068daf8898b3f` (key held by the owner) |
| Consensus | XDPoS. V1 from block 0, V2 from block 900. Period 2 s, epoch 900, gap 450 |
| Hash-based signatures | from V2 round **22500** (genesis `config.xonePqProfileLab.activeFromRound`), about block 23400. Before it every V2 seal, vote and timeout is plain ECDSA (65 B) |
| Frame transactions | type `0x06` from `config.bogotaTime` = 1798618691 (2026-12-30 08:18 UTC) |
| Masternodes | 4 (the key rows below) |
| Started | 2026-12-30 (UTC) |

## Signature

| Item | Value |
|---|---|
| Pair (genesis `config.xonePqProfileLab.pair`) | `ecdsa+leansphincs` |
| Scheme | leanSPHINCS, 144-bit parameters, stateless hash-based |
| Library used by the network | crate `lean_sphincs` of [leanVM](https://github.com/leanEthereum/leanVM), rev `c61a17c4349fc810cb3715cf6d7ae71a871da365` |
| Public key | 36 B |
| Hash-based signature | 5,646 B |
| Hybrid signature | ECDSA (65 B), then the leanSPHINCS signature (5,646 B) = **5,711 B** |
| Where | header `validator` field (seal) of a block whose round is 22500 or later; each signature in a QC (votes) or TC (timeouts) whose own round is 22500 or later. The first hash-based block therefore still carries an ECDSA QC |
| Rule | both halves must verify. Stateless: no leaf index |

## Signed message (both halves sign the same 36 bytes)

Same as the other networks (see [`../20252/scheme.md`](../20252/scheme.md)):

`msg36 = keccak256(preimage) (32 B) || 0x58 0x44 0x01 || kind code (1 B)`, kinds vote = 1, timeout = 2, seal = 3.

leanSPHINCS signs these 36 bytes directly. It has no context string: the kind code in the message separates seals, votes and timeouts.

## Masternode keys (genesis `config.xonePqProfileLab.keys`)

Each row holds the masternode address, its leanSPHINCS public key and a proof of possession (`pop`).

| # | Address | Public key (key set 1) |
|---|---|---|
| 1 | `0xfc7b6de033e176a0705dff4b3cd3b7b350ae5b46` | `0xfe0b8b6c7ae34a03cd741ce8a993beb584aef7441ca8c378933cb37a1f2bfe1a3dc2312e` |
| 2 | `0x1532b86b13b0f04d562bec8f22295b5e111aeb90` | `0x9a1c7369bac81a186d7f8aaa07c18a49e74853de6779ec08ff74ed9da54280c6e8066360` |
| 3 | `0x4e9815982bfb2b6a4c03dd975485373c51d5843c` | `0x4e0300ed27e9443c13b76afb0a4dfb267fc138c3dd496e8e13137e959aff1e78bd5556d7` |
| 4 | `0xfb44b681e374a20088bb2780d809c8a60a73a90b` | `0x253da0fff7193fe8a0124ccffabd4d2fc8adaba8f81a6ec25bfce636f500b56bfb1321a2` |

**The keys change.** The library allows 340,000 signatures for each key, and a masternode makes about 1.25 a round. So the genesis holds eight key sets (`nextKeysets`), and a new one takes over every 240 epochs (about 5 days, about 270,000 signatures). Verify a seal, vote or timeout with the key set of its epoch.

| Key set | From | `originRound` |
|---|---|---|
| 1 | round 22500 | 22500 |
| 2 | epoch 241 (round 216000) | 216000 |
| 3 | epoch 481 (round 432000) | 432000 |
| 4 | epoch 721 (round 648000) | 648000 |
| 5 | epoch 961 (round 864000) | 864000 |
| 6 | epoch 1201 (round 1080000) | 1080000 |
| 7 | epoch 1441 (round 1296000) | 1296000 |
| 8 | epoch 1681 (round 1512000) | 1512000 |

The last set runs out about 40 days after the start. The network must stop or restart before then.

Other fields of the profile row: `timeoutForm` = `roundOnly`, `switchCommittee` = `headView`, `rosterCheck` = `setOnly`, `missingInputs` = `pendingNotCounted`, `keysetHash` of set 1 = `0x668f2d0d012d179a795d73d581c0b0740f660930319598d5ba8c5edc30f44cc9`.

## Transactions: type `0x06` with a leanSPHINCS proof

An account is a small contract that holds `keccak256(public key)` in storage slot 0. It approves a transaction only when a PROOF frame on the verifier `0x81a3` proves a leanSPHINCS signature of the transaction's signature hash. The patch has a tool for it, `crates/xone-pq-profile/examples/sphincs_frame_tx.rs`. In your xone-rs folder:

```sh
T="cargo run --locked --release -q -p xone-pq-profile --example sphincs_frame_tx --"
$T new my.seed                        # makes a key; my.seed is secret
$T deploy my.seed                     # creation code: send it from a funded ordinary account,
                                      #   cast send --rpc-url http://127.0.0.1:8254 --private-key <key> --create <code>
# send at least 2 txdc to the new contract address, then (nonce = eth_getTransactionCount of that address):
$T pay my.seed 20254 <contract address> <nonce> <to> <wei>
curl -s -H 'content-type: application/json' -d '{"jsonrpc":"2.0","id":1,"method":"eth_sendRawTransaction","params":["<output>"]}' http://127.0.0.1:8254
```

Before 2026-12-30 08:18 UTC the chain refuses type `0x06`. These commands have not been run on a live chain yet.

## Reach

The RPC and the p2p port are public. To join, follow [`../JOIN.md`](../JOIN.md).
