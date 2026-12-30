# Join a network

You run a full node that checks every block, including every hash-based signature, from block 0. Networks: `20252` (leanXMSS-144), `20254` (leanSPHINCS), `20258` (SLH-DSA-SHA2-128s), `20260` (leanXMSS-160).

## 1. Get access

**Reading blocks needs no access.** The RPC of each network's follower is public over HTTPS, so you can write and test verifiers against real blocks now:

| Network | Public RPC |
|---|---|
| 20252 | `https://xones-mac-mini.tail9b1caf.ts.net:8443/20252` |
| 20254 | `https://xones-mac-mini.tail9b1caf.ts.net:8443/20254` |
| 20258 | `https://xones-mac-mini.tail9b1caf.ts.net:8443/20258` |
| 20260 | `https://xones-mac-mini.tail9b1caf.ts.net:8443/20260` |

```sh
curl -s -H 'content-type: application/json' -d '{"jsonrpc":"2.0","id":1,"method":"eth_getBlockByNumber","params":["0x385",false]}' https://xones-mac-mini.tail9b1caf.ts.net:8443/20252
```

**Syncing a node needs no access either.** The p2p port is public through a small TLS tunnel. Keep this running while your node runs (Python 3.8 or later, nothing to install):

```sh
python3 networks/p2p-tunnel.py
```

It listens on `127.0.0.1` ports 35205 (20252), 39205 (20254), 37205 (20258) and 36205 (20260), which are the addresses in the `bootnodes.txt` files. You do not need Tailscale, an account or an open port on your side. `join.sh` starts it for you.

## Quick way

From your clone of this repository (needs git, curl, jq, python3, clang and [rustup](https://rustup.rs); the first build takes about 5 to 10 minutes):

```sh
networks/join.sh start     # builds, then starts all four; or name one: start 20258
networks/join.sh check     # your block, the network's block, and whether the hashes match
networks/join.sh stop
```

`STATS_NAME=<your-node-name> networks/join.sh start` also shows your nodes on [SkyNet](https://skynet.xdcindia.com), a public dashboard. Steps 2 to 4 do the same by hand.

## 2. Build xOne

You need git, a C compiler, clang and [rustup](https://rustup.rs) (`ops/check-build-deps.sh` in xone-rs lists what is missing on Linux). The right Rust version installs by itself. Run this next to your clone of this repository:

```sh
git clone https://github.com/xOneSH/xone-rs && cd xone-rs
git checkout 3b0d83e5ee6e5549d37948f1e050d91688883c49
git apply ../xone-hash-sig-follower/patches/xone-rs-3b0d83e5-hash-sig.patch
cargo build --locked --release -p xone --features pq-profiles-lab
cargo test --locked --release -p xone-pq-profile --test slhdsa128s --test lean_sphincs
```

The patch is needed for all four networks, and it changed on 30 December 2026: an older build does not know `activeFromRound`, so rebuild. It adds the later start of the hash-based signatures, makes the `pq-profiles-lab` feature compile in the public tree, and adds the `ecdsa+slhdsa128s` pair for 20258 and the `ecdsa+leansphincs` pair for 20254. A build without the feature refuses these genesis files.

## 3. Run

```sh
ID=20252    # or 20254, 20258, 20260
NET=../xone-hash-sig-follower/networks/$ID
./target/release/xone --override.genesis $NET/genesis.json --networkid $ID \
  --bootnodes "$(cat $NET/bootnodes.txt)" --datadir ./data-$ID --syncmode full \
  --nat none --port 3$((ID % 1000))0 --authrpc.port $((9000 + ID % 1000)) \
  --http --http.port $((8000 + ID % 1000)) --cache 512 --ipcdisable
```

To show your node on [SkyNet](https://skynet.xdcindia.com), add `--ethstats "<your-node-name>:public@stats.xdcindia.com:443"`. The dashboard is public, so choose a name you are happy to show.

## 4. Check

Block 0 must be equal to `genesis-hash.txt`, and a recent block must have the same hash on your node and on the RPC:

```sh
b() { curl -s -H 'content-type: application/json' -d "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"eth_getBlockByNumber\",\"params\":[\"$2\",false]}" $1 | jq -r '.result.hash'; }
ME=http://127.0.0.1:$((8000 + ID % 1000)); RPC=$(cat $NET/rpc.txt)
b $ME 0x0; cat $NET/genesis-hash.txt
b $ME 0x385; b $RPC 0x385       # block 901, the first V2 block (still ECDSA)
```

For test funds, see "Test funds" in [`README.md`](README.md).

Test results and measurements: [`RESULTS.md`](RESULTS.md).
