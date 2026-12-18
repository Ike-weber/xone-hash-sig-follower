# xOne instructions: build, apply the hash-based signatures, sync to our networks

These steps use only the public repository https://github.com/xOneSH/xone-rs. The network owner runs the four networks and puts their files in [`networks/`](networks/README.md). Start a network only when the table there shows it as **live**.

## 1. Host

- Linux x86_64 or aarch64 (Ubuntu or Debian is documented). On Windows, use WSL2 and keep the source and the datadirs on the Linux filesystem (`docs/ops/wsl2.md`). On macOS, read `docs/ops/macos-arm64.md`.
- At least 4 cores, 16 GB RAM, and 100 GB free disk. The release build alone uses about 10 GB. The SLH-DSA network grows by more than 1 GB a day.
- The p2p port (default 30303, TCP and UDP) must be able to reach the bootnodes in `networks/<id>/bootnodes.txt`.

## 2. Build xOne

```sh
git clone https://github.com/xOneSH/xone-rs && cd xone-rs
git rev-parse HEAD                    # record this commit in your report
ops/check-build-deps.sh               # lists missing packages; add --install to install them (apt)
cargo build --locked --release -p xone
./target/release/xone --version
./target/release/xone doctor
```

- The toolchain is pinned in `rust-toolchain.toml` (Rust 1.94.0). rustup installs it.
- `check-build-deps.sh` needs: a C compiler and make (libmdbx), clang and libclang (bindgen), git and python3.
- The leanXMSS lab `labs/pq/leanvm/` is a separate workspace and needs Rust 1.95 or later.

Do a baseline check before you change code: the unchanged build must run. For example, follow Apothem for a few minutes:

```sh
./target/release/xone --network apothem --datadir ./apothem-data --http
```

## 3. Apply the hash-based signatures

Only hash-based post-quantum signatures are used. Do not add ML-DSA or any lattice scheme.

The unchanged build cannot follow our networks. It accepts only 65-byte (ECDSA) seals, and it has no verifier for these schemes. You add them.

### 3.1 Where the code is

| What | File in xone-rs | What to change |
|---|---|---|
| Seal length check | `crates/xone-consensus/src/verify/header.rs:342` (`verify_v2`) | Accept the hybrid seal (65-byte ECDSA + hash-based part) after the activation block. Check both parts (AND). |
| Seal verification | `crates/xone-consensus/src/verify/header.rs` | Verify the hash-based part of the seal against the signer's public key. |
| QC (votes) and TC (timeouts) | `crates/xone-consensus/src/v2/cert.rs`: `trait Scheme`, `verify_qc_with`, `verify_tc_with` | Add a scheme that verifies the hybrid vote and timeout signatures. `Secp` is the ECDSA example. |
| QC check during sync | `crates/xone-consensus/src/v2/syncinfo.rs`, `crates/xone-consensus/src/verify/header.rs` (`verify_qc`) | Use the same hybrid scheme. |
| Hybrid groundwork | `crates/xone-primitives/src/crypto_hybrid.rs`, `crypto.rs` | Reserved ids, sizes, `PqVerifier`, `verify_hybrid`. SLH-DSA-128s is id `0x0004` (32 B key, 7,856 B signature). Add the leanXMSS and leanSPHINCS ids. |
| leanSPHINCS frame proof | `crates/xone-evm/src/frame*.rs`, `crates/xone-builder/src/txpool/frame.rs` | Add the proof-frame verifier at `0x81a3` (network 20254 only). On 20254 the seals, votes and timeouts also use leanSPHINCS: use the same verifier in the seal check and in the `Scheme` of `v2/cert.rs`. |
| Genesis config | `crates/xone-chainspec/` | Read the activation blocks and the public keys that our `genesis.json` holds. |
| Scheme notes | `docs/pq/standards.md`, `docs/pq/implementations.md`, `docs/pq/hybrid.md`, `labs/pq/leanvm/` | Background and crate choices. |

### 3.2 The four verifiers

| Scheme | Network | Library to start from | Context / parameters |
|---|---|---|---|
| leanXMSS-144 | 20252 | leanVM / leanSig (see `labs/pq/leanvm/`) | context `leanXMSS:n18:h32:w4v72T147` |
| leanXMSS-160 | 20260 | leanVM, 160-bit parameter set | context `leanXMSS:h32w4T160` |
| SLH-DSA-SHA2-128s | 20258 | `fips205 0.5.0` (pure Rust) | FIPS 205. Seals, votes and timeouts = ECDSA (65 B) + SLH-DSA (7,856 B); exact layout and key location in `networks/20258/scheme.md`. Also type `0x50` account transactions. |
| leanSPHINCS | 20254 | leanSig (stateless) | Seals, votes and timeouts (ECDSA + leanSPHINCS), and EIP-8141 proof frames, verifier `0x81a3` |

**The source of truth is `networks/<id>/scheme.md`.** It gives, for each network: the byte layout of the seal, the vote and the timeout; the exact message (digest) that is signed; the activation blocks; and where the public keys are. If it differs from `docs/pq/hybrid.md` in xone-rs, follow `scheme.md`.

### 3.3 Rules

- A hybrid signature is valid only when **both** parts are valid (ECDSA AND hash-based).
- Before the activation block, keep the old rule (65-byte ECDSA only).
- Check the exact length of each part. Refuse trailing bytes.
- Test each verifier with the reference test vectors of its scheme **before** you connect it to the node. Keep the tests in the repository (`cargo test`).
- Add one negative test for each scheme: change one byte of a real signature from our network. The node must refuse the block.

## 4. Sync to our networks

For each network id (20252, 20254, 20258, 20260), use a separate datadir and separate ports:

```sh
ID=20260
./target/release/xone \
  --override.genesis ../xone-hash-sig-follower/networks/$ID/genesis.json \
  --networkid $ID \
  --bootnodes "$(grep ^enode ../xone-hash-sig-follower/networks/$ID/bootnodes.txt | paste -sd,)" \
  --datadir ./data-$ID \
  --syncmode full \
  --port 3$((ID % 1000))0 \
  --http --http.port $((8000 + ID % 1000)) \
  --verbosity 3
```

- `--override.genesis` initialises the datadir from the file on the first start.
- `--networkid` must be equal to the chain id in the genesis.
- Use `--syncmode full`, so that your node verifies every block from block 0.
- Stop with Ctrl-C. The next start continues from the same head.

**First check: block 0.**

```sh
curl -s -X POST -H 'content-type: application/json' \
  --data '{"jsonrpc":"2.0","id":1,"method":"eth_getBlockByNumber","params":["0x0",false]}' \
  127.0.0.1:$((8000 + ID % 1000)) | jq -r .result.hash
cat ../xone-hash-sig-follower/networks/$ID/genesis-hash.txt
```

The two values must be equal. If they are not, you do not have the correct genesis. Do not continue.

**Progress:** `eth_syncing` and `eth_blockNumber` on your node, compared with `eth_blockNumber` on the RPC in `networks/$ID/rpc.txt`.

## 5. Prove that the build is correct

At the tip and at 10 sampled heights (for example, spread from the activation block to the tip), compare your node and our RPC:

```sh
for N in <heights>; do
  H=$(printf '0x%x' $N)
  for U in 127.0.0.1:$((8000 + ID % 1000)) $(cat ../xone-hash-sig-follower/networks/$ID/rpc.txt); do
    curl -s -X POST -H 'content-type: application/json' \
      --data "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"eth_getBlockByNumber\",\"params\":[\"$H\",false]}" $U \
      | jq -r '[.result.number, .result.hash, .result.stateRoot] | join(" ")'
  done
done
```

Each pair of lines must be equal. Also record:

- the number of hash-based signatures that your node verified, and the result of the tampered-signature test;
- the time to the tip, the disk use (`du -sh data-$ID`), and the CPU time spent in signature verification (use `perf`, or timers in your verifier).

If a block fails verification or a hash is different: find the first block that is different, fix the verifier or the parameters, and sync again.

## 6. Transactions

**Get test funds first.** Make your own account on each network (finding out how is part of the task), ask the owner for faucet funds in an issue (see "Test funds (txdc)" in `networks/README.md`), and check the balance on your own node.

Send each transaction **through your own node** (`eth_sendRawTransaction` on your HTTP port), so it goes from your node to the masternodes over p2p. Then check that your node imported the block that holds it and verified all of its signatures:

| Network | Transaction |
|---|---|
| 20252, 20260 | A value transfer (ECDSA account). The hash-based part is the seal and the votes of the block. |
| 20258 | A type `0x50` (post-quantum account) transaction signed with SLH-DSA-128s. |
| 20254 | A type `0x06` frame transaction with a leanSPHINCS proof frame. |

For each transaction, record:

- the transaction hash and the block number;
- `eth_getTransactionReceipt` on your node: `status` = `0x1`;
- the sender and the recipient balance before and after, on your node and on the RPC in `rpc.txt` (they must be equal);
- that the block hash and `stateRoot` on your node are equal to the RPC.

Also send one transaction back to another participant's address, if more than one person syncs.

## 7. Stage 2 (optional): sign

1. Make a hash-based key with your build, for one network.
2. Send the network owner your ECDSA address and your hash-based public key. Do not send the secret key.
3. The owner registers you as a masternode.
4. Start your node with mining and your keys. Record at least one full epoch of your seals and votes that the other nodes accept.

Keep the leanXMSS signing state safe. If you use one leaf two times, an attacker can forge your signature.

## 8. Deliver

- One commit on a branch of your fork of xone-rs, with the task ID first in the message. Record the commit hash in this task.
- A report with the results of steps 4 to 6 (and 7 if done), the measurements, and your recommended scheme for consensus and for accounts.
