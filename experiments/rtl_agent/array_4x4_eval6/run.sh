#!/usr/bin/env bash
set -euo pipefail

experiment=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
project=$(cd -- "$experiment/../../.." && pwd)
runtime="$HOME/.local/share/morphcore"

if [[ $# != 2 || ( "$1" != sim && "$1" != finish ) ]]; then
  printf 'Usage: %s {sim|finish} <output-directory>\n' "$0" >&2
  exit 2
fi

action=$1
mkdir -p -- "$2"
output=$(cd -- "$2" && pwd)
rtl=(
  experiments/rtl_agent/sky130_pe_finish_20261129_123031/rtl/eval6.sv
  rtl/processing_element/morphcore_mac.sv
  rtl/pe_array/morphcore_array.sv
  rtl/pe_array/morphcore_array_4x4.sv
)

if [[ "$action" == sim ]]; then
  crew="$project/agents/siliconcrew"
  # The 4x4 testbench also instantiates the legacy 2x2 design for cross-checking.
  PYTHONPATH="$crew" "$runtime/siliconcrew-codex-0.172.0/bin/python" - \
    "$crew/workspace/morphcore" "$output" "${rtl[@]/#/$project/}" \
    "$project/rtl/pe_array/morphcore_array_2x2.sv" \
    "$project/verification/testbench/tb_morphcore_array_4x4.sv" <<'PYTHON'
import json
import sys
from pathlib import Path

from src.tools.sim_manager import run_sim_isolated

workspace, output, *sources = sys.argv[1:]
run = run_sim_isolated(
    workspace=workspace,
    verilog_files=sources,
    top_module="tb_morphcore_array_4x4",
    mode="rtl",
    platform="sky130hd",
    pass_marker="MORPHCORE_ARRAY_4X4 TEST PASSED",
)
metadata = {key: run.get(key) for key in (
    "id", "status", "top", "passMarkerFound", "vcdPath", "provenance", "failure", "stdoutTail", "stderrTail"
)}
print(json.dumps(metadata, indent=2))
if run["status"] == "passed" and run.get("passMarkerFound"):
    (Path(output) / "sim_run_id.txt").write_text(run["id"] + "\n")
else:
    raise SystemExit(1)
PYTHON
  exit
fi

flow="$runtime/orfs_flow/flow"
test -f "$flow/Makefile"
tools=/OpenROAD-flow-scripts/tools/install
container_rtl=("${rtl[@]/#//morphcore/}")

docker run --rm --pull=never --network none --cpus=4 --memory=6g \
  -v "$flow:/orfs-flow/flow:ro" -v "$project:/morphcore:ro" -v "$output:/work" \
  -w /orfs-flow/flow -e QT_QPA_PLATFORM=offscreen \
  --entrypoint make morphcore-orfs-agent:local \
  FLOW_HOME=/orfs-flow/flow WORK_HOME=/work \
  DESIGN_CONFIG=/morphcore/physical/sky130hd/morphcore_array_4x4/config.mk \
  "VERILOG_FILES=${container_rtl[*]}" FLOW_VARIANT=eval6_10ns NUM_CORES=4 \
  "OPENROAD_EXE=$tools/OpenROAD/bin/openroad" "YOSYS_EXE=$tools/yosys/bin/yosys" \
  KLAYOUT_CMD=/usr/bin/klayout finish >"$output/finish.log" 2>&1
