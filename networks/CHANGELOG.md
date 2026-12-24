# Network changes

| Date | Chain id | Change | Block 0 hash |
|---|---|---|---|
| 2026-12-19 | all | Repository created. Networks not started. | - |
| 2026-12-19 | 20252 | Started: leanXMSS-144, 4 masternodes + 1 full-history follower. Hash-based signing from block 900. | `0xf664e7f02167df20ecd0f91051aa83d7cb01dd3f598cfff92001af0b73b57cf4` |
| 2026-12-19 | 20260 | Started: leanXMSS-160, 4 masternodes + 1 full-history follower. Hash-based signing from block 900. | `0xa4cae48cec04a9b2f3195f33f466d65b5161229a32e816006687a88b88445176` |
| 2026-12-19 | 20258 | Started: SLH-DSA-SHA2-128s seals, votes and timeouts (new `ecdsa+slhdsa128s` pair in the owner's xOne build), 4 masternodes + 1 follower. Hash-based signing from block 900. | `0xe0453965269d0a25f78e1807e53f583a936db1fd9a87974ee788855e04a43442` |
| 2026-12-19 | 20252, 20260, 20258 | Nodes moved from a VM to native macOS (block import from ~8 s to ~0.1 s). Same genesis, keys and bootnodes. | unchanged |
| 2026-12-19 | 20252, 20260, 20258 | Live: from block 901 every seal and every QC signature is the hybrid size (1,959 B, 2,329 B, 7,921 B); 2.00 s blocks; all 5 nodes agree on the block hash. | unchanged |
| 2026-12-24 | 20252 | **New genesis, new keys, new chain.** The chain runs V2 with ECDSA only first; the hash-based signatures start later (`activeFromRound`). Delete the old data directory. | `0xdcc86f7cbd7a6f1531aba9563b05a273b76040df6d955bfb4fa877bb1c1cd9b2` |
| 2026-12-24 | 20260 | **New genesis, new keys, new chain.** The chain runs V2 with ECDSA only first; the hash-based signatures start later (`activeFromRound`). Delete the old data directory. | `0xd093dcf51c10ecc79061fbd0fcc241f7e0c07701dc4a32bad4c74349fb19f8e9` |
| 2026-12-24 | 20258 | **New genesis, new keys, new chain.** The chain runs V2 with ECDSA only first; the hash-based signatures start later (`activeFromRound`). Delete the old data directory. | `0x2975dfd8f7f4bee3eb9bc3e5b5d5c19d3d31a874ff5c1d7ad357f0196d4f584f` |
