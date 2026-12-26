# Join a network

You run a full node that checks every block, including every hash-based signature, from block 0. Networks: `20252` (leanXMSS-144), `20258` (SLH-DSA-SHA2-128s), `20260` (leanXMSS-160).

## 1. Get access

**Reading blocks needs no access.** The RPC of each network's follower is public over HTTPS, so you can write and test verifiers against real blocks now:

| Network | Public RPC |
|---|---|
| 20252 | `https://xones-mac-mini.tail9b1caf.ts.net:8443/20252` |
| 20258 | `https://xones-mac-mini.tail9b1caf.ts.net:8443/20258` |
| 20260 | `https://xones-mac-mini.tail9b1caf.ts.net:8443/20260` |

```sh
curl -s -H 'content-type: application/json' -d '{"jsonrpc":"2.0","id":1,"method":"eth_getBlockByNumber","params":["0x385",false]}' https://xones-mac-mini.tail9b1caf.ts.net:8443/20252
```

**Syncing a node needs access.** The bootnodes are on a private Tailscale network:

1. Install [Tailscale](https://tailscale.com/download) and sign in with your own account.
2. Open an issue in this repository named `Access: <your name>` and say how the owner can reach you privately. The owner sends you a **share link** for the host `100.76.192.104`. Never post a share link in an issue.
3. Accept the link, then check that the RPC answers:

```sh
curl -s -H 'content-type: application/json' -d '{"jsonrpc":"2.0","id":1,"method":"eth_blockNumber","params":[]}' http://100.76.192.104:35305
```

If the shared host shows another IP in your Tailscale app, use that IP in place of `100.76.192.104` in the commands below.

## Quick way

After step 1, from your clone of this repository (needs git, curl, jq, clang and [rustup](https://rustup.rs); the first build takes about 5 to 10 minutes):

```sh
networks/join.sh start     # builds, then starts all three; or name one: start 20258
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
cargo test --locked --release -p xone-pq-profile --test slhdsa128s
```

The patch is needed for all three networks. It makes the `pq-profiles-lab` feature compile in the public tree, and adds the `ecdsa+slhdsa128s` pair for 20258. A build without the feature refuses these genesis files.

## 3. Run

```sh
ID=20252    # or 20258, 20260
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
b $ME 0x385; b $RPC 0x385       # block 901, the first with hash-based signatures from the parent
```

For test funds, see "Test funds" in [`README.md`](README.md).

Test results and measurements: [`RESULTS.md`](RESULTS.md).
