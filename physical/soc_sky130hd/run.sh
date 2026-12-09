#!/usr/bin/env bash
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
proj=$(cd -- "$here/../.." && pwd)
flow="$HOME/.local/share/morphcore/orfs_flow/flow"
work="$here/artifacts"
target=${1:-finish}
variant=${FLOW_VARIANT:-tt_10ns}
case "$target" in synth|floorplan|place|cts|grt|route|finish|drc|lvs|metadata) ;; *) echo "Unsupported target $target" >&2; exit 2;; esac
[[ "$variant" =~ ^[a-zA-Z0-9_-]+$ ]] || exit 2
case "$variant" in
  tt_10ns) source_rel=experiments/soc_system/generated/morphcore_soc.v;;
  serial_m_rim_10ns|serial_m_rim_north_10ns|serial_m_rim_north_eco_10ns) source_rel=experiments/soc_ab/serial_m_candidate/generated/morphcore_soc.v;;
  ibex_wb_10ns|ibex_wb_rim_10ns) source_rel=experiments/soc_timing/variants/ibex_wb/generated/morphcore_soc.v;;
  prefetch_10ns|prefetch_rim_10ns|prefetch_rim_abc_10ns|prefetch_rim_north_10ns) source_rel=experiments/soc_timing/variants/prefetch/generated/morphcore_soc.v;;
  pool_guard_10ns) source_rel=experiments/soc_timing/variants/pool_guard/generated/morphcore_soc.v;;
  cnn_pipe_10ns) source_rel=experiments/soc_timing/variants/cnn_pipe/generated/morphcore_soc.v;;
  *) echo "Add the RTL source for unknown variant $variant" >&2; exit 2;;
esac
test -s "$proj/$source_rel"
test -s "$here/agent-seed.mk"
mkdir -p "$work" "$here/evidence/$variant"
date -Is
tools=/OpenROAD-flow-scripts/tools/install
docker run --rm --pull=never --network none --cpus=4 --memory=6g \
  -v "$flow:/orfs-flow/flow:ro" -v "$flow/scripts/load.tcl:/upstream/load.tcl:ro" -v "$here/soc-load.tcl:/orfs-flow/flow/scripts/load.tcl:ro" -v "$here/detail-place.tcl:/orfs-flow/flow/scripts/detail_place.tcl:ro" -v "$proj:/morphcore:ro" -v "$work:/work" \
  -w /orfs-flow/flow -e QT_QPA_PLATFORM=offscreen \
  --entrypoint make morphcore-orfs-agent:local FLOW_HOME=/orfs-flow/flow \
  WORK_HOME=/work DESIGN_CONFIG=/morphcore/physical/soc_sky130hd/config.mk \
  FLOW_VARIANT="$variant" "VERILOG_FILES=/morphcore/$source_rel" NUM_CORES=4 \
  "OPENROAD_EXE=$tools/OpenROAD/bin/openroad" "YOSYS_EXE=$tools/yosys/bin/yosys" \
  KLAYOUT_CMD=/usr/bin/klayout "$target" 2>&1 | tee "$here/evidence/$variant/$(date +%Y%m%d-%H%M%S)-$target.log"
date -Is
