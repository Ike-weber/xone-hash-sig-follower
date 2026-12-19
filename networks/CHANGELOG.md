# Network changes

| Date | Chain id | Change | Block 0 hash |
|---|---|---|---|
| 2026-12-19 | all | Repository created. Networks not started. | - |
| 2026-12-19 | 20252 | Started: leanXMSS-144, 4 masternodes + 1 full-history follower. Hash-based signing from block 900. | `0xf664e7f02167df20ecd0f91051aa83d7cb01dd3f598cfff92001af0b73b57cf4` |
| 2026-12-19 | 20260 | Started: leanXMSS-160, 4 masternodes + 1 full-history follower. Hash-based signing from block 900. | `0xa4cae48cec04a9b2f3195f33f466d65b5161229a32e816006687a88b88445176` |
| 2026-12-19 | 20258 | Started: SLH-DSA-SHA2-128s seals, votes and timeouts (new `ecdsa+slhdsa128s` pair in the owner's xOne build), 4 masternodes + 1 follower. Hash-based signing from block 900. | `0xe0453965269d0a25f78e1807e53f583a936db1fd9a87974ee788855e04a43442` |
| 2026-12-19 | 20252, 20260, 20258 | Nodes moved from a VM to native macOS (block import from ~8 s to ~0.1 s). Same genesis, keys and bootnodes. | unchanged |
| 2026-12-19 | 20252, 20260, 20258 | Live: from block 901 every seal and every QC signature is the hybrid size (1,959 B, 2,329 B, 7,921 B); 2.00 s blocks; all 5 nodes agree on the block hash. | unchanged |
