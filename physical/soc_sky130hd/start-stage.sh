#!/usr/bin/env bash
# Run a bounded ORFS target in Docker Desktop even if the teaching terminal closes.
set -euo pipefail
p=$(cd -- "$(dirname -- "$0")" && pwd)
proj=$(cd -- "$p/../.." && pwd)
flow="$HOME/.local/share/morphcore/orfs_flow/flow"
v=${1:?variant}; target=${2:?make target}
case "$v" in
  tt_10ns) rtl=experiments/soc_system/generated/morphcore_soc.v;;
  serial_m_rim_10ns|serial_m_rim_north_10ns|serial_m_rim_north_eco_10ns) rtl=experiments/soc_ab/serial_m_candidate/generated/morphcore_soc.v;;
  ibex_wb_10ns|ibex_wb_rim_10ns) rtl=experiments/soc_timing/variants/ibex_wb/generated/morphcore_soc.v;;
  prefetch_10ns|prefetch_rim_10ns|prefetch_rim_abc_10ns|prefetch_rim_north_10ns) rtl=experiments/soc_timing/variants/prefetch/generated/morphcore_soc.v;;
  pool_guard_10ns) rtl=experiments/soc_timing/variants/pool_guard/generated/morphcore_soc.v;;
  cnn_pipe_10ns) rtl=experiments/soc_timing/variants/cnn_pipe/generated/morphcore_soc.v;;
  *) exit 2;;
esac
case "$target" in finish-from-grt|do-5_1_grt|finish-from-cts|synth|floorplan|place|cts|grt|route|finish|drc|do-4_1_cts) ;; *) exit 2;; esac
if [[ -n "$(docker ps -q --filter "label=morphcore.physical.variant=$v")" ]]; then
  echo "A running physical stage already owns $v" >&2
  exit 1
fi
e="$p/evidence/$v"; mkdir -p "$p/artifacts" "$e"
test -s "$proj/$rtl"
log="$target-$(date +%Y%m%d-%H%M%S)"
extra_make=()
actual_target=$target
if [[ "$target" == finish-from-cts || "$target" == finish-from-grt ]]; then
  actual_target=finish
  rel=results/sky130hd/morphcore_soc/$v
  checkpoints=(4_1_cts.odb 4_cts.sdc)
  if [[ "$target" == finish-from-grt ]]; then checkpoints+=(5_1_grt.odb); fi
  for f in "${checkpoints[@]}"; do
    test -s "$p/artifacts/$rel/$f"
    sha256sum "$p/artifacts/$rel/$f" >> "$e/$log.checkpoint-sha256"
    extra_make+=(-o "/work/$rel/$f")
  done
fi
sha256sum "$proj/$rtl" > "$e/$log.rtl-sha256"
tools=/OpenROAD-flow-scripts/tools/install
docker run -d --pull=never --network none --cpus=3 --memory=6g \
  --label "morphcore.physical.variant=$v" --name "morphcore-soc-$v-$log" \
  -v "$flow:/orfs-flow/flow:ro" -v "$flow/scripts/load.tcl:/upstream/load.tcl:ro" -v "$p/soc-load.tcl:/orfs-flow/flow/scripts/load.tcl:ro" -v "$p/detail-place.tcl:/orfs-flow/flow/scripts/detail_place.tcl:ro" \
  -v "$proj:/morphcore:ro" -v "$p/artifacts:/work" -v "$e:/evidence" \
  -w /orfs-flow/flow -e QT_QPA_PLATFORM=offscreen -e STAGE_LOG="$log" \
  --entrypoint bash morphcore-orfs-agent:local -c '
    date -Iseconds > "/evidence/$STAGE_LOG.start"
    make "$@" > "/evidence/$STAGE_LOG.log" 2>&1
    rc=$?
    echo "$rc" > "/evidence/$STAGE_LOG.exit"
    date -Iseconds > "/evidence/$STAGE_LOG.end"
    exit "$rc"
  ' bash FLOW_HOME=/orfs-flow/flow WORK_HOME=/work DESIGN_CONFIG=/morphcore/physical/soc_sky130hd/config.mk \
  "VERILOG_FILES=/morphcore/$rtl" FLOW_VARIANT="$v" NUM_CORES=3 \
  "OPENROAD_EXE=$tools/OpenROAD/bin/openroad" "YOSYS_EXE=$tools/yosys/bin/yosys" KLAYOUT_CMD=/usr/bin/klayout "${extra_make[@]}" "$actual_target"
echo "$e/$log.log"
