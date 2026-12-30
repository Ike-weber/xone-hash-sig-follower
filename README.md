# Task: add hash-based quantum signatures to a locally built xOne, join our four hash-based networks, sync to the tip, and justify which scheme is best

**Repository to build:** https://github.com/xOneSH/xone-rs (public, AGPL-3.0-or-later)
**Networks:** four networks that the network owner runs, with all four hash-based signatures active (see [`networks/`](networks/README.md)). The owner shares the genesis files, bootnodes and RPC endpoints in this repository.
**xOne instructions:** [`XONE.md`](XONE.md) (build, apply the signatures, sync, check, transact).
**Task ID:** `XHS-1`
**Assignee:** _to be set_
**Status:** open, 30 December 2026. All four networks run, and anyone can join them: [`networks/JOIN.md`](networks/JOIN.md).

## What

We run four networks. They have the same XDPoS V2 consensus. Each network uses a different hash-based signature:

| Our chain id | Hash-based signature | Where it is used | Signature / public key |
|---|---|---|---|
| **20252** | leanXMSS, 144-bit profile (stateful) | ECDSA + leanXMSS on every seal, vote and timeout | 1,894 B / 36 B |
| **20258** | SLH-DSA-SHA2-128s, NIST FIPS 205 (stateless) | ECDSA + SLH-DSA on every seal, vote and timeout, and SLH-DSA type `0x50` account transactions | 7,856 B / 32 B |
| **20260** | leanXMSS, 160-bit profile, full 2^32-leaf keys (stateful) | ECDSA + leanXMSS-160 on every seal, vote and timeout | 2,264 B / 40 B |
| **20254** | leanSPHINCS (stateless) | ECDSA + leanSPHINCS on every seal, vote and timeout, and EIP-8141 frame transactions with a leanSPHINCS proof frame checked by verifier `0x81a3` | 5,646 B / 36 B |

The four networks copy the design of the xOneSH signature networks 5052, 5058, 5060 and 5054. The sizes in the table were measured on those networks on 18 December 2026.

**Only hash-based signatures.** No network uses a lattice scheme (ML-DSA, FN-DSA). The classical half of each hybrid signature is ECDSA; the post-quantum half is always hash-based.

**Change from 5058:** on 5058 the seals are ML-DSA-65 and SLH-DSA is only a backup for votes and timeouts from block 5,400. On 20258 every seal, vote and timeout is SLH-DSA from the activation block. Its block size is not measured yet (expected larger than the 27,827 B of 5058).

**Change from 5054:** on 5054 the consensus is plain ECDSA and leanSPHINCS is used only in transactions. On 20254 the consensus is also hash-based (leanSPHINCS), so 20254 is the stateless hash-based consensus that is compared with the stateful leanXMSS consensus of 20252 and 20260. Its block size is not measured yet.

The assignee:

1. **Builds xOne locally** from the public repository.
2. **Adds the hash-based signatures to xOne:**
   - leanXMSS-144
   - leanXMSS-160
   - SLH-DSA-128s for seals, votes and timeouts
   - leanSPHINCS for seals, votes and timeouts, and the leanSPHINCS frame proof

   She tests each verifier with the reference test vectors of its scheme first.
3. **Joins our four networks** with her node, from the genesis files and bootnodes in [`networks/`](networks/README.md).
4. **Syncs each network to the tip.**
5. **Proves that the build is correct.** At the tip and at 10 sampled heights, her block `hash` and `stateRoot` are equal to those of our RPC. Every hash-based signature in those blocks verifies. A tampered signature fails.
6. **Makes one transaction on each network.** Her node imports and verifies the block that holds it.
7. **Signs with her own hash-based key (stage 2, optional).** Her node joins one network as a masternode and signs its seals, votes and timeouts with hash-based signatures.
8. **Recommends one scheme**, with her own measurements.

## Why

- **Independent verification.** A second node, built separately, checks each scheme end to end on a running chain. This is the proof that the scheme works.
- **A choice from data.** The four networks have the same consensus and different signatures. The choice comes from measured numbers, not from papers.
- **No external dependency.** We control the genesis, the bootnodes and the restarts, so the task does not wait on another team.

## Why we must run the networks (checked 18-19 December 2026)

- **A chain id is not sufficient.** Each genesis is made for each run with new signer keys. The genesis hash covers block 0 (signers and balances), so peers refuse a node that does not have the exact file. None of these networks is built into xOne or into the installer at https://xone.sh/operators/.
- **The public build stops at the first hash-based block.** `crates/xone-consensus/src/verify/header.rs:342` accepts only a 65-byte (ECDSA) seal. The hash-based seals are 1,959 B, 3,374 B and 2,329 B. Adding the verifiers is the core of this task.
- **The header encoding does not change.** The stock XDC header RLP gives the live block hashes on all four reference networks. Only signature checks must be added.

## Phase A: what the network owner does first

1. Run the four networks with all four hash-based signatures active, as specified in [`networks/SPEC.md`](networks/SPEC.md).
2. Publish in [`networks/`](networks/README.md), for each network:
   - `genesis.json` and the block 0 hash;
   - bootnodes (enode URLs) on a public IP, with the p2p port open;
   - the read RPC URL, to compare her results;
   - the activation blocks of the hash-based signatures;
   - the parameters of each scheme: the leanXMSS context strings, the byte layout of the seal and the vote, the message that is signed, and where the public keys are (the genesis key registry).
3. Send faucet txdc to each participant who asks (see "Test funds" in `networks/README.md`).
4. Keep the networks running until the task is accepted. Record restarts in `networks/CHANGELOG.md`.

## Phase B: what she does (owner: assignee)

The full commands and the code locations are in [`XONE.md`](XONE.md).

1. **Build the node.**
   ```sh
   git clone https://github.com/xOneSH/xone-rs && cd xone-rs
   ops/check-build-deps.sh
   cargo build --locked --release -p xone
   ./target/release/xone doctor
   ```
2. **Add the four verifiers.** Test each with its reference vectors before she connects it to the node.
3. **Join each network:**
   ```sh
   ./target/release/xone --override.genesis networks/<id>/genesis.json --networkid <id> \
     --bootnodes "$(paste -sd, networks/<id>/bootnodes.txt)" --datadir ./data-<id> --http
   ```
   Then check that block 0's hash is equal to `networks/<id>/genesis-hash.txt`.
4. **Sync to the tip.** Record the time to the tip, the disk use, and the CPU time spent in signature verification.
5. **Compare with our RPC.** At the tip and at 10 sampled heights, `eth_getBlockByNumber` must give the same `hash` and `stateRoot` on her node and on our RPC.
6. **Make transactions:**

   | Network | Transaction |
   |---|---|
   | 20252, 20260 | A value transfer. The hash-based part is the seal and the votes of the block that holds it. |
   | 20258 | A type `0x50` (post-quantum account) transaction signed with SLH-DSA-128s. |
   | 20254 | A type `0x06` frame transaction with a leanSPHINCS proof frame. |

7. **Stage 2 (optional): sign.** She makes a hash-based key with her build and sends us her ECDSA address and her hash-based public key. We register her as a masternode on one network. Her node then signs, and the other nodes accept her signatures.
8. **Write the comparison and the recommendation.**

## Acceptance

- The node builds from the public repository with the commands above.
- Her node syncs all four networks to the tip. `hash` and `stateRoot` match at the tip and at 10 sampled heights on each network.
- Every hash-based signature in the synced blocks verifies. Her node refuses one tampered signature on each network.
- She received txdc on each network and her node shows the correct balance.
- One transaction on each network, sent through her own node, with receipt status `0x1`, confirmed in a block that her node verified.
- A written comparison with her measurements, and one recommended scheme for consensus and one for accounts.
- Stage 2, if done: at least one full epoch of her seals and votes accepted by our nodes.

## Which scheme is best (expected answer; her measurements must confirm it)

**For consensus (seals, votes, timeouts): leanXMSS-160.**

1. **Security.** 160-bit is the parameter set that Ethereum is moving to (merged 15 December 2026).
2. **Size.** Its signature is 2,264 B. SLH-DSA-128s is 7,856 B and leanSPHINCS 5,646 B. On the reference networks the head block was 9,910 B (5060) against 27,827 B (5058, SLH-DSA votes only), about 2.8 times smaller. At one block every 2 s, that is about 428 MB a day against at least 1.2 GB a day. With SLH-DSA seals as well, 20258 will be larger; her numbers give the real value.
3. **Aggregation.** leanXMSS signatures can be aggregated into one leanVM proof. SLH-DSA has no aggregation.
4. **Cost.** It is only about 370 B larger than leanXMSS-144, for 16 more bits of security.
5. **Risks.**
   - *Stateful keys.* If a validator uses a leaf twice, an attacker can forge a signature. The validator must protect its signing state.
   - *Key build cost.* A full 2^32-leaf key takes a long time to build.

**For accounts and wallets: a stateless scheme (leanSPHINCS or SLH-DSA).** Users cannot keep signing state safe across devices and restores. SLH-DSA is the NIST standard (FIPS 205). leanSPHINCS is the Ethereum EIP-8141 direction and is smaller (5,646 B against 7,856 B).

**leanSPHINCS for consensus (20254): to be measured.** It is stateless, so a validator cannot break its key by reusing a leaf, but its signature is 5,646 B against 2,264 B for leanXMSS-160. Her numbers decide if the safety of a stateless key is worth the larger blocks.

**SLH-DSA for consensus (20258): standard but largest.** It is the NIST standard and stateless, but it has the largest signatures and the largest blocks.

Her report gives these numbers for each scheme:
- signature size;
- block size and growth per day;
- verify time per signature and per block;
- time to tip, and the CPU share of verification;
- for stage 2: key build time and sign time.

## 80% of the way to ASD-STE100

1. The network owner runs the four networks and publishes their files in `networks/`.
2. She builds xOne from the public repository.
3. She adds the four hash-based verifiers and tests them with the reference vectors.
4. She syncs each network to the tip.
5. She compares the hashes and the state roots with our RPC.
6. She sends one transaction on each network and checks the block that holds it.
7. She measures, writes the comparison and recommends one scheme.
8. She records the commit hash on this task.

## Diagrams

```mermaid
flowchart LR
  subgraph Us["Phase A: networks of the owner"]
    A["20252 leanXMSS-144"]
    B["20258 SLH-DSA-128s"]
    C["20260 leanXMSS-160"]
    D["20254 leanSPHINCS consensus + frames"]
  end
  R["github.com/xOneSH/xone-rs"] -->|build + 4 verifiers| X["Her xOne node"]
  G["networks/: genesis, bootnodes, RPC"] --> X
  X -->|sync to tip| A & B & C & D
  X --> V["hash + stateRoot equal our RPC"]
```

## Images

Add one screenshot for each network: her node's tip next to our RPC's tip.

## Prompt

Build xOne from `github.com/xOneSH/xone-rs` (`cargo build --locked --release -p xone`). Add verifiers for four hash-based signatures:
- leanXMSS-144 (network 20252);
- leanXMSS-160 with full 2^32-leaf keys (20260);
- SLH-DSA-SHA2-128s seals, votes and timeouts, and SLH-DSA `0x50` transactions (20258);
- leanSPHINCS seals, votes and timeouts, and leanSPHINCS proof frames, verifier `0x81a3` (20254).

Test each verifier with its reference vectors. Join each network with the genesis file and bootnodes in `networks/<id>/` and sync to the tip. Then:
- At the tip and at 10 sampled heights, check that `hash` and `stateRoot` are equal to our RPC.
- Send one transaction on each network from the test account in `networks/README.md`. Confirm that your node verifies the block that holds it.
- Measure the signature size, block growth, verify time and time to tip.
- Recommend one scheme for consensus and one for accounts, with the numbers.

Use one commit, with the task ID `XHS-1` first in the message.

## Workflow

1. Wait until `networks/` shows all four networks as live.
2. Build.
3. Add and test the verifiers.
4. Sync to the tip and compare the hashes.
5. Make the transactions.
6. Measure and recommend.
7. Commit, push, and record the commit hash.

## Loop

1. Sync a network.
2. If a block fails verification or a hash is different, find the first block that is different.
3. Fix the verifier or the parameters.
4. Do these steps again until all four networks match at the tip.

## Graph

```mermaid
flowchart LR
  A0["Phase A: networks live"] --> A["Build"] --> B["Verifiers + vectors"] --> C["Sync 4 networks"] --> D["Hashes match at tip"] --> E["Transactions verified"] --> F["Comparison + choice"]
```

## Layout

| Item | Where |
|---|---|
| Network files | `networks/<id>/` in this repository |
| Build | `README.md`, `ops/check-build-deps.sh`, `rust-toolchain.toml` (1.94.0) in xone-rs |
| leanXMSS groundwork | `labs/pq/leanvm/` in xone-rs (separate workspace; leanVM needs Rust 1.95+) |
| SLH-DSA crate | `fips205 0.5.0` (`docs/pq/implementations.md` in xone-rs) |
| Scheme comparison | `docs/pq/standards.md` in xone-rs |
| Seal length check to extend | `crates/xone-consensus/src/verify/header.rs:342` in xone-rs |

## Flow

```mermaid
flowchart TD
  A["Block from our network"] --> B{"All hash-based signatures valid in her xOne?"}
  B -->|yes| C["Import, compare the hash with our RPC"]
  B -->|no| D["Refuse, log the first bad block"]
  C --> E{"hash and stateRoot equal?"}
  E -->|yes| F["Next block, until the tip"]
  E -->|no| D
```

## Summary

The network owner runs four hash-based signature networks and publishes their genesis files, bootnodes and RPCs here. She builds xOne from the public repository, adds the four hash-based verifiers, joins our networks and syncs them to the tip with hashes and state roots equal to ours, and sends one verified transaction on each. As an option, she also signs as a masternode with her own hash-based key.

Expected recommendation (her numbers must confirm it):
- **Consensus: leanXMSS-160.** 160-bit security, blocks about 2.8 times smaller than SLH-DSA, aggregation, and the Ethereum direction.
- **Accounts: a stateless scheme**, leanSPHINCS or SLH-DSA.

Open points:
- The bootnodes must be reachable from her machine.
- The network owner confirms that every network has no ML-DSA activation (seals, votes, timeouts, accounts).
- Stage 2: which network she signs on.
