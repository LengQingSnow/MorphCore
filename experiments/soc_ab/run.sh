#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
work=${SOC_AB_WORK:-$HOME/projects/morphcore-soc-ab}
out="$here/results"
mkdir -p "$work" "$out"
mounts=(--rm --pull=never --network none --user "$(id -u):$(id -g)" --cpus=1.5 --memory=3500m -v "$root:/project:ro" -v "$work:/work" -v "$out:/out")
mode=${1:-all}
variant=${2:-original}
case "$variant" in original|eval6) ;; *) exit 2;; esac
case "$mode" in
 archive|restore)
  python3 -B "$here/freeze.py" "$mode" "$work"
  ;;
 prepare)
  docker run "${mounts[@]}" morphcore-ibex:3.8.1 python3 /project/experiments/soc_ab/prepare.py
  docker run "${mounts[@]}" morphcore-ibex:3.8.1 python3 /project/experiments/soc_ab/trace_main.py
  ;;
 sim|frame)
  mkdir -p "$out/$variant"
  docker run "${mounts[@]}" -e MODE="$mode" -e V="$variant" morphcore-ibex:3.8.1 bash -c '
   set -eu; cd /work/$V
   verilator --cc --exe --build -j 2 --trace-saif --trace-depth 99 --timescale-override 1ns/1ns --top-module soc_ab_probe --unroll-count 72 -Wno-UNOPTFLAT -Wno-fatal /project/experiments/sram22_1k_finish/macro/sram22_256x32m4w8.v morphcore_soc.v /project/experiments/soc_ab/soc_ab_probe.sv /work/serial_trace.cc > /out/$V/build.log 2>&1 || { tail -40 /out/$V/build.log; exit 1; }
   cd /out/$V
   if [[ $MODE == frame ]]; then export MORPHCORE_FRAME_SAIF=1; fi
   /work/$V/obj_dir/Vsoc_ab_probe infer /project/models/mnist/frames/int8_0.bin > $MODE.log 2>&1 || { tail -20 $MODE.log; exit 1; }
   tail -3 $MODE.log
   '
  ;;
 synth)
  mkdir -p "$out/$variant"
  flow="$HOME/.local/share/morphcore/orfs_flow/flow"
  mkdir -p "$work/$variant/orfs"
  docker run "${mounts[@]}" -v "$work/$variant/morphcore_soc.v:/project/experiments/soc_system/generated/morphcore_soc.v:ro" -v "$flow:/orfs-flow/flow:ro" \
    -w /orfs-flow/flow --entrypoint make morphcore-orfs-agent:local FLOW_HOME=/orfs-flow/flow \
    WORK_HOME="/work/$variant/orfs" DESIGN_CONFIG=/project/physical/soc_sky130hd/config.mk \
    FLOW_VARIANT=tt_10ns NUM_CORES=1 OPENROAD_EXE=/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad \
    YOSYS_EXE=/OpenROAD-flow-scripts/tools/install/yosys/bin/yosys KLAYOUT_CMD=/usr/bin/klayout synth > "$out/$variant/synth.log" 2>&1 || { tail -35 "$out/$variant/synth.log"; exit 1; }
  cp "$work/$variant/orfs/reports/sky130hd/morphcore_soc/tt_10ns/synth_stat.txt" "$out/$variant/synth_stat.txt"
  ;;
 *) echo 'Usage: bash run.sh prepare | sim {original|eval6} | synth original' >&2; exit 2;;
esac
