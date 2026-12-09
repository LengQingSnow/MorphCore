#!/usr/bin/env bash
set -euo pipefail
base=$(cd "$(dirname "$0")" && pwd)
proj=$(cd "$base/../.." && pwd)
v=${1:?variant}
[[ "$v" =~ ^[a-zA-Z0-9_]+$ ]]
fix=${2:-0}
[[ "$fix" == 0 || "$fix" == 1 ]]
design="$base/artifacts/results/sky130hd/morphcore_soc/$v"
out="$base/evidence/$v/grid-audit-$(date +%Y%m%d-%H%M%S)"
flow="$HOME/.local/share/morphcore/orfs_flow/flow"
mkdir -p "$out"
sha256sum "$design/5_1_grt.odb" "$design/4_cts.sdc" > "$out/inputs.sha256"
docker run --rm --network none --cpus=1.5 --memory=1380m --memory-swap=1550m -e FIX_ROW_POLARITY="$fix" \
  -v "$base/audit-grt.tcl:/audit.tcl:ro" -v "$proj:/project:ro" -v "$flow:/flow:ro" \
  -v "$design:/design:ro" -v "$out:/proof" --entrypoint /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad \
  morphcore-orfs-agent:local -no_init -exit -threads 2 /audit.tcl 2>&1 | tee "$out/grid.log"
