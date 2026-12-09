#!/usr/bin/env bash
set -euo pipefail

experiment=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
project=$(cd -- "$experiment/../../.." && pwd)
experiment_rel=${experiment#"$project/"}

if [[ $# != 1 ]]; then
  printf 'Usage: %s <output-directory>\n' "$0" >&2
  exit 2
fi
mkdir -p -- "$1"
output=$(cd -- "$1" && pwd)
flow="$HOME/.local/share/morphcore/orfs_flow/flow"
test -f "$flow/Makefile"
tools=/OpenROAD-flow-scripts/tools/install

rtl=(
  /morphcore/experiments/rtl_agent/sky130_pe_finish_20261129_123031/rtl/eval6.sv
  /morphcore/rtl/processing_element/morphcore_mac.sv
  /morphcore/rtl/pe_array/morphcore_array.sv
  /morphcore/rtl/pe_array/morphcore_array_4x4.sv
  /morphcore/rtl/npu/morphcore_k_accumulator.sv
)

docker run --rm --pull=never --network none --cpus=4 --memory=6g \
  -v "$flow:/orfs-flow/flow:ro" -v "$project:/morphcore:ro" -v "$output:/work" \
  -w /orfs-flow/flow -e QT_QPA_PLATFORM=offscreen \
  --entrypoint make morphcore-orfs-agent:local \
  FLOW_HOME=/orfs-flow/flow WORK_HOME=/work \
  DESIGN_CONFIG=/morphcore/physical/sky130hd/morphcore_array_4x4/config.mk \
  DESIGN_NAME=morphcore_k_accumulator "SDC_FILE=/morphcore/$experiment_rel/constraint.sdc" \
  "FASTROUTE_TCL=/morphcore/$experiment_rel/fastroute.tcl" \
  "VERILOG_FILES=${rtl[*]}" FLOW_VARIANT=compute_10ns NUM_CORES=4 \
  "OPENROAD_EXE=$tools/OpenROAD/bin/openroad" "YOSYS_EXE=$tools/yosys/bin/yosys" \
  KLAYOUT_CMD=/usr/bin/klayout finish >"$output/finish.log" 2>&1
