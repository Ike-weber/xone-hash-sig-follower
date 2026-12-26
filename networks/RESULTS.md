# Test results, 25 December 2026

One Mac mini (M4, 10 cores, 16 GB) ran all 15 network nodes and the separate joining node, so these results include no real network delay.
The Mac was heavily overloaded for part of the run (load average 100 to 365).

## Checks

The joining node was built from a fresh download with `networks/join.sh`. It had its own data and no validator keys.

| Check | 20252 | 20260 | 20258 |
|---|---|---|---|
| Joined and reached the tip within 42 seconds (about 860 blocks) | yes | yes | yes |
| `hash` and `stateRoot` equal at 15 heights from 0 to the tip | yes | yes | yes |
| Hash-based signatures in every sampled block from 901 | yes | yes | yes |
| Transfer from the faucet through the joining node, receipt `0x1`, balances equal | yes | yes | yes |
| Transfer signed by a new account through the joining node, receipt `0x1`, balances equal | yes | yes | yes |
| Real chain accepted, and a block with one altered signature byte refused (hash-based half, ECDSA half, vote) | yes | yes | yes |

Transactions (faucet, then new account):

| Network | Block | Transaction |
|---|---|---|
| 20252 | 926 | `0x00632052a13db60dd132602dc2d96fcb9858ff168429cd943c4a7d5374f61d14` |
| 20252 | 927 | `0xb2243c67857b4f70f07342d562363e46f527f33b358757ce0af709dc8e32d877` |
| 20260 | 926 | `0xfc96fa6c5d433328563f9c21fc07ceeecac3bbb82a8f7239ec00570e6284bc6a` |
| 20260 | 927 | `0x74f52f3aad0ada0218835bb08c97299f89357075e869eddc900ffe4c11646df6` |
| 20258 | 942 | `0x6d5bb82da443e58e66394dacd7f4ed4e9ec160c03c29eca2afe85ef9bd0c2b83` |
| 20258 | 943 | `0xd831a4b0d7024367c7ea4a3e6f206ce6dbfefa6cfdb82970fadf4dbdebf286c0` |

The altered blocks were tested by exporting the real chain (930 to 944 blocks), changing one byte in the last block, and importing it with
`xone import --verify-only`. For 20258 this needs the import fix in the current patch: without it, the command also refuses the real chain.

xOne's signature test suites with the patch: 85 passed, 0 failed, 1 marked ignored.

## Measurements

| | 20252 leanXMSS-144 | 20260 leanXMSS-160 | 20258 SLH-DSA-128s |
|---|---|---|---|
| Hash-based signature | 1,894 B | 2,264 B | 7,856 B |
| Signature with its ECDSA half | 1,959 B | 2,329 B | 7,921 B |
| Empty block, 4 masternodes (612 B with ECDSA only) | 8,415 B | 9,895 B | 32,263 B |
| Growth at one empty block every 2 s | 364 MB/day | 428 MB/day | 1,394 MB/day |
| Verify one hash-based signature (median) | 0.012 ms | 0.014 ms | 0.525 ms |
| Same, 4 signatures in a block (calculated) | 0.05 ms | 0.06 ms | 2.1 ms |
| Sealing a block, including signing (median, loaded Mac) | 73 ms | 86 ms | 581 ms |
| Average time per block since 901 (target 2 s) | 2.02 s | 2.01 s | 2.94 s |
| Longest gap between blocks | 5 s | 3 s | 73 s |
| Follower CPU, share of one core | 0.75% | 0.80% | 2.27% |

ECDSA recovery took 0.058 ms on the same machine. The 73-second gap came while the load average was above 300.
With the load back to normal, the last 60 blocks averaged 2.0 s on 20252 and 20260, and 2.18 s on 20258 (longest gap 3 s).

## Recommendation

- **Consensus: leanXMSS-160.** It costs about 18% more block space than leanXMSS-144 for a larger security margin, and verifies faster than ECDSA.
  SLH-DSA-128s works, but a masternode needs over half a second to sign, which leaves little room in a 2-second block.
  The price of leanXMSS is state: a signing position used twice allows forgery, so a key must never run in two places or be restored from an old copy.
- **Accounts: leanSPHINCS-160, once it has been tested on a live chain.** Wallets are copied and restored, so accounts need a stateless scheme.
  It verifies in 0.032 ms with a 6,772-byte signature, against 0.525 ms and 7,856 bytes for SLH-DSA-128s.
  SLH-DSA-128s is the conservative alternative because it is a NIST standard (FIPS 205).

## Not covered

- 20254 (leanSPHINCS) does not run: xOne cannot sign consensus messages with it. The leanSPHINCS numbers are from a benchmark, not a chain.
- Transactions were signed with ECDSA. SLH-DSA account transactions (type `0x50`) are not active on 20258.
- No node on a second machine has joined yet. A second machine has reached all three RPCs and confirmed block 0.
- Committees larger than 4, and running as a masternode (stage 2).
- The verifiers are xOne's own plus the patch in `patches/`. They are not an independent implementation.
