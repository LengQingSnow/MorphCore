#!/usr/bin/env bash
# Arguments: absolute or relative SKY130A PDK directory, a new working directory.
set -euo pipefail
proj=$(cd -- "$(dirname -- "$0")/.." && pwd -P)
export SKY130A=$(realpath "${1:?specify the path ending in sky130A}")
work=${2:?specify a new working directory}
(cd "$SKY130A" && sha256sum --check "$proj/timing/pdk.sha256")
mkdir -- "$work"
cd -- "$work"
python3 -B "$proj/timing/join_rc.py" "$proj/spef/morphcore_soc.spef" "$proj/spef/openframe_project_wrapper.spef" "$proj/verilog/dv/pin-map.csv" combined.spef
openroad -no_init -threads 4 -exit "$proj/timing/verify.tcl" 2>&1 | tee replay.log
python3 -B "$proj/timing/leaf_check.py" replay TT SS FF
python3 -B "$proj/timing/summary.py" replay
