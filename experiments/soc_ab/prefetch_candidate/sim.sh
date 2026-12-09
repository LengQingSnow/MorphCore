#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
up=${IBEX_WORK:-$HOME/projects/morphcore-ibex}/ibex
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
for which in orig good bad; do
  if [[ $which == orig ]]; then src="$up/rtl/ibex_prefetch_buffer.sv"; else src="$here/ibex_prefetch_buffer.sv"; fi
  if [[ $which == bad ]]; then
    sed 's/assign fetch_inc_d = valid_new_req \& ~valid_req_q;/assign fetch_inc_d = valid_new_req \& ~valid_req_q \& ~branch_i;/' "$src" > "$tmp/bad-source.sv"
    src="$tmp/bad-source.sv"
  fi
  sed "s/module ibex_prefetch_buffer #/module pf_$which #/" "$src" > "$tmp/pf_$which.sv"
done
docker run --rm --pull=never --network none --user "$(id -u):$(id -g)" --cpus=1 --memory=600m \
  -v "$up:/up:ro" -v "$tmp:/work:ro" morphcore-ibex:3.8.1 sv2v -DSYNTHESIS -I/up/vendor/lowrisc_ip/ip/prim/rtl \
    /up/rtl/ibex_fetch_fifo.sv /work/pf_orig.sv /work/pf_good.sv /work/pf_bad.sv > "$tmp/all.v"
for ra in 0 1; do
  iverilog -g2012 -s tb_fetch "-Ptb_fetch.ResetAll=$ra" -o "$tmp/sim" "$tmp/all.v" "$here/tb_fetch.sv"
  vvp "$tmp/sim" | tee "$here/results/simulation-$ra.log"
done
