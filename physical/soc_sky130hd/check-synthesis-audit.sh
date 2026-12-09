#!/usr/bin/env bash
# Compare the RTL-derived generic Boolean network with the physically used technology map.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
audit=$(realpath -e "${1:?synthesis audit folder}")
[[ "$audit" == "$here/evidence/"*"/synthesis-audit-"* ]]
grep -qx PHYSICAL_REPLAY_BYTE_IDENTICAL "$audit/replay.status"
out="$audit/cec-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$out"
flow="$HOME/.local/share/morphcore/orfs_flow/flow"
name="morphcore-mapped-cec-$(date +%s)"
docker run -d --network none --name "$name" --cpus=2 --memory=1300m --memory-swap=1450m --entrypoint python3 \
   -e LEC_DATA_MODE=sampled -e LEC_CELL_MODEL=liberty -e PATH=/OpenROAD-flow-scripts/tools/install/yosys/bin:/usr/local/bin:/usr/bin:/bin \
   -v "$here/routed-cec.py:/cec.py:ro" -v "$here/aig-cec.py:/aig-cec.py:ro" -v "$flow:/flow:ro" -v "$audit:/inputs:ro" \
   -v "$root/experiments/sram22_1k_finish/macro/sram22_256x32m4w8.v:/macro.v:ro" \
   -v "$out:/out" -w /out morphcore-orfs-agent:local /cec.py /inputs/reference.v /inputs/mapped.v morphcore_soc 13
echo "$name"
