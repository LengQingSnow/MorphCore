#!/usr/bin/env bash
set -euo pipefail
p=$(cd -- "$(dirname -- "$0")" && pwd)
proj=$(cd -- "$p/../.." && pwd)
flow="$HOME/.local/share/morphcore/orfs_flow/flow"
v=${FLOW_VARIANT:-tt_10ns}
stage=${1:-rtl-to-synth}
case "$stage" in rtl-to-synth|synth-to-finish) ;; *) exit 2;; esac
[[ "$v" =~ ^[a-zA-Z0-9_-]+$ ]] || exit 2
r="/work/results/sky130hd/morphcore_soc/$v"
logdir="$p/evidence/$v/lec"
mkdir -p "$logdir"
gold=/morphcore/experiments/soc_system/generated/morphcore_soc.v
gate="$r/1_synth.v"
if [[ "$stage" == synth-to-finish ]]; then gold=$gate; gate="$r/6_final.v"; fi
lib="/orfs/platforms/sky130hd/work_around_yosys/formal_pdk.v"
sram="/morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8.v"
{
  for side in gold gate; do
    printf '[%s]\n' "$side"
    printf 'read_verilog -lib %s\n' "$sram"
    if [[ "$side" == "gate" || "$stage" == "synth-to-finish" ]]; then printf 'read_verilog -sv %s\n' "$lib"; fi
    if [[ "$side" == gold ]]; then design=$gold; else design=$gate; fi
    printf 'read_verilog -sv %s\n' "$design"
  done
  cat <<'EQY'
[script]
hierarchy -check -top morphcore_soc
proc
flatten
select -assert-count 13 morphcore_soc/t:sram22_256x32m4w8
expose -evert morphcore_soc/t:sram22_256x32m4w8
prep -flatten -top morphcore_soc
memory_map
opt -full
check -assert

[strategy sat]
use sat
depth 10
EQY
} > "$logdir/$stage.eqy"
# EQY runs create a new directory. Preserve older evidence on a retry.
run="$stage-$(date +%Y%m%d-%H%M%S)"
docker run --rm --pull=never --network none --cpus=2 --memory=3g \
  -v "$p/tools:/stage:ro" -v "$logdir:/logs" -v "$flow:/orfs:ro" \
  -v "$proj:/morphcore:ro" -v "$p/artifacts:/work:ro" \
  -v /usr/lib/python3/dist-packages/click:/runtime/click:ro -e PYTHONPATH=/runtime \
  -e PATH=/stage/eqy/bin:/OpenROAD-flow-scripts/tools/install/yosys/bin:/usr/local/bin:/usr/bin:/bin \
  --entrypoint /stage/eqy/bin/eqy morphcore-orfs-agent:local -j 2 -d "/logs/$run" "/logs/$stage.eqy" 2>&1 | tee "$logdir/$run.log"
python3 "$p/check_lec_ports.py" "$logdir/$run/gold.il" "$logdir/$run/gate.il" | tee "$logdir/$run-ports.log"
