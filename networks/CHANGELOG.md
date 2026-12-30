# Network changes

| Date | Chain id | Change | Block 0 hash |
|---|---|---|---|
| 2026-12-19 | all | Repository created. Networks not started. | - |
| 2026-12-19 | 20252 | Started: leanXMSS-144, 4 masternodes + 1 full-history follower. Hash-based signing from block 900. | `0xf664e7f02167df20ecd0f91051aa83d7cb01dd3f598cfff92001af0b73b57cf4` |
| 2026-12-19 | 20260 | Started: leanXMSS-160, 4 masternodes + 1 full-history follower. Hash-based signing from block 900. | `0xa4cae48cec04a9b2f3195f33f466d65b5161229a32e816006687a88b88445176` |
| 2026-12-19 | 20258 | Started: SLH-DSA-SHA2-128s seals, votes and timeouts (new `ecdsa+slhdsa128s` pair in the owner's xOne build), 4 masternodes + 1 follower. Hash-based signing from block 900. | `0xe0453965269d0a25f78e1807e53f583a936db1fd9a87974ee788855e04a43442` |
| 2026-12-19 | 20252, 20260, 20258 | Nodes moved from a VM to native macOS (block import from ~8 s to ~0.1 s). Same genesis, keys and bootnodes. | unchanged |
| 2026-12-19 | 20252, 20260, 20258 | Live: from block 901 every seal and every QC signature is the hybrid size (1,959 B, 2,329 B, 7,921 B); 2.00 s blocks; all 5 nodes agree on the block hash. | unchanged |
| 2026-12-24 | 20252, 20260, 20258 | Stopped at block 6957: the host was reset, and its keys and chain data are gone. These chains cannot continue. | - |
| 2026-12-25 | 20252 | New chain, same chain id: leanXMSS-144, new masternode keys, faucet, bootnode and RPC. Same fork schedule; hash-based signing from block 900. 4 masternodes + 1 full-history follower. | `0xed2db68530c6db49c686b08d08acb14247dd10209add7eb7a52cb6d4aa99f7d2` |
| 2026-12-25 | 20260 | New chain, same chain id: leanXMSS-160, new masternode keys, faucet, bootnode and RPC. Same fork schedule; hash-based signing from block 900. 4 masternodes + 1 full-history follower. | `0x5c29c24627cd7957f6d75e3fd5b5d567988b462c22dbb412af9af2aa894f8a66` |
| 2026-12-25 | 20258 | New chain, same chain id: SLH-DSA-SHA2-128s, new masternode keys, faucet, bootnode and RPC. Same fork schedule; hash-based signing from block 900. 4 masternodes + 1 full-history follower. | `0x4745bb8b093867b297e7e0e429b993aa033cff1c459ed70f104738aeda945a3f` |
| 2026-12-28 | 20252, 20260, 20258 | Stopped; keys and chain data deleted. These chains cannot continue. | - |
| 2026-12-30 | 20252 | New chain, same chain id: leanXMSS-144, new masternode keys, faucet and bootnode. V2 from block 900 with ECDSA; hash-based signing from round 17100 (about block 18000). 4 masternodes + 1 full-history follower. P2p is public through `p2p-tunnel.py`. | `0xc104db296c041b3cfbdf4fc393b55075b9f23f43fe8231ff6fccb7a350d4c12c` |
| 2026-12-30 | 20260 | New chain, same chain id: leanXMSS-160, new masternode keys, faucet and bootnode. V2 from block 900 with ECDSA; hash-based signing from round 18900 (about block 19800). 4 masternodes + 1 full-history follower. P2p is public through `p2p-tunnel.py`. | `0xe172b49e49dfc487df63ebe14cd9e7c05b54f3e0eea0ee4bf1c4de43793d5e36` |
| 2026-12-30 | 20258 | New chain, same chain id: SLH-DSA-SHA2-128s, new masternode keys, faucet and bootnode. V2 from block 900 with ECDSA; hash-based signing from round 20700 (about block 21600). 4 masternodes + 1 full-history follower. P2p is public through `p2p-tunnel.py`. | `0x35d94555a9bcf0fdf52cf8695d3c350d1f356bbef1f8044a680e984df6354d5b` |
| 2026-12-30 | 20254 | Started: leanSPHINCS (new `ecdsa+leansphincs` pair in the patch). V2 from block 900 with ECDSA; hash-based signing from round 22500 (about block 23400); eight key sets, a new one every 240 epochs; type `0x06` transactions from 2026-12-30 08:18 UTC. 4 masternodes + 1 full-history follower. | `0xee179bc2e76b3816c9a946e44f2b128cbf2b90bc95702068ef688e076b8fe687` |
| 2026-12-30 | all | The patch changed (adds leanSPHINCS): `join.sh` rebuilds by itself. Nodes already on 20252, 20258 or 20260 do not need the new build. | unchanged |
