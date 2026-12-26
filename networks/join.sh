#!/usr/bin/env bash
# Join the networks: builds the patched xOne once, starts one node per network, and compares it with the RPC.
#   networks/join.sh start [id...]   build if needed, then start (default: 20252 20258 20260)
#   networks/join.sh check [id...]   compare your node with the network
#   networks/join.sh stop  [id...]   stop your nodes (the data stays; start continues from it)
# Data, logs and the build go to $WORK (default ~/xone-join). The RPC is public; the bootnode needs Tailscale: see JOIN.md.
set -euo pipefail
REV=3b0d83e5ee6e5549d37948f1e050d91688883c49
here=$(cd "$(dirname "$0")" && pwd); WORK=${WORK:-$HOME/xone-join}; X=$WORK/xone-rs/target/release/xone
cmd=${1:-}; [ $# -gt 0 ] && shift; ids=("$@"); [ $# -gt 0 ] || ids=(20252 20258 20260)
for t in git curl jq; do command -v $t >/dev/null || { echo "missing: $t"; exit 1; }; done
rpc() { curl -s -m 10 -H 'content-type: application/json' -d "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"$2\",\"params\":$3}" "$1"; }
head_of() { local h; h=$(rpc "$1" eth_blockNumber '[]' | jq -r '.result // empty' 2>/dev/null) || true; [ -n "$h" ] && echo $((h)) || echo -1; }
hash_of() { rpc "$1" eth_getBlockByNumber "[\"$(printf '0x%x' "$2")\",false]" | jq -r '.result.hash // "none"' 2>/dev/null || echo none; }
build() {
  [ -x "$X" ] && return
  command -v cargo >/dev/null || { echo "missing: Rust, see https://rustup.rs"; exit 1; }
  mkdir -p "$WORK"; [ -d "$WORK/xone-rs" ] || git clone https://github.com/xOneSH/xone-rs "$WORK/xone-rs"
  ( cd "$WORK/xone-rs"; git checkout -q $REV; p=$here/../patches/xone-rs-3b0d83e5-hash-sig.patch
    git apply --reverse --check "$p" 2>/dev/null || git apply "$p"
    cargo build --locked --release -p xone --features pq-profiles-lab )
}
case $cmd in
start) build
  for id in "${ids[@]}"; do net=$here/$id; n=$((id % 1000)); r=$(cat "$net/rpc.txt")
    [ "$(head_of "$r")" -ge 0 ] || { echo "$id: cannot reach $r"; exit 1; }
    bn=$(sed 's/.*@//;q' "$net/bootnodes.txt")
    ! command -v nc >/dev/null || nc -z -w 8 "${bn%:*}" "${bn##*:}" >/dev/null 2>&1 || { echo "$id: cannot reach the bootnode $bn. Is Tailscale connected, and was the host shared with you?"; exit 1; }
    if [ -f "$WORK/$id.pid" ] && kill -0 "$(cat "$WORK/$id.pid")" 2>/dev/null; then echo "$id: already running"; continue; fi
    extra=(); [ -z "${STATS_NAME:-}" ] || extra=(--ethstats "$STATS_NAME-$id:public@stats.xdcindia.com:443")
    nohup "$X" --override.genesis "$net/genesis.json" --networkid "$id" --bootnodes "$(cat "$net/bootnodes.txt")" \
      --datadir "$WORK/data-$id" --syncmode full --nat none --port 3${n}0 --authrpc.port $((9000 + n)) \
      --http --http.port $((8000 + n)) --cache 512 --ipcdisable ${extra[@]+"${extra[@]}"} >>"$WORK/$id.log" 2>&1 &
    echo $! >"$WORK/$id.pid"; echo "$id: started, log $WORK/$id.log"
  done ;;
check) bad=0
  for id in "${ids[@]}"; do me=http://127.0.0.1:$((8000 + id % 1000)); r=$(cat "$here/$id/rpc.txt"); a=$(head_of "$me"); b=$(head_of "$r")
    if [ "$a" -lt 0 ] || [ "$b" -lt 0 ]; then echo "$id: no answer (your node $a, network $b)"; bad=1; continue; fi
    c=$((a < b ? a : b)); ok=yes; [ "$(hash_of "$me" 0)" = "$(cat "$here/$id/genesis-hash.txt")" ] || ok=NO
    for k in $((c / 4)) $((c / 2)) "$c"; do h=$(hash_of "$me" $k); { [ "$h" != none ] && [ "$h" = "$(hash_of "$r" $k)" ]; } || ok=NO; done
    [ $ok = yes ] || bad=1; echo "$id: your block $a, network block $b, hashes match: $ok"
  done; exit $bad ;;
stop) for id in "${ids[@]}"; do if [ -f "$WORK/$id.pid" ]; then kill "$(cat "$WORK/$id.pid")" 2>/dev/null || true; echo "$id: stopped"; : >"$WORK/$id.pid"; fi; done ;;
*) sed -n '2,6p' "$0"; exit 2 ;;
esac
