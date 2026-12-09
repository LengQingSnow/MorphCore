#!/usr/bin/env bash
set -euo pipefail
p=$(cd -- "$(dirname -- "$0")" && pwd)
proj=$(cd -- "$p/../.." && pwd)
flow="$HOME/.local/share/morphcore/orfs_flow/flow"
v=${FLOW_VARIANT:-tt_10ns}
[[ "$v" =~ ^[a-zA-Z0-9_-]+$ ]] || exit 2
mkdir -p "$p/evidence/$v"
r="/work/results/sky130hd/morphcore_soc/$v"
host_r="$p/artifacts/results/sky130hd/morphcore_soc/$v"
sha256sum "$host_r"/6_final.{odb,sdc,spef,gds,v} \
  "$flow/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib" \
  "$proj/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib" \
  > "$p/evidence/$v/final-audit-inputs.sha256"
docker run --rm --pull=never --network none --cpus=3 --memory=4g \
  -v "$flow:/orfs-flow/flow:ro" -v "$proj:/morphcore:ro" -v "$p/artifacts:/work:ro" \
  -v "$p/evidence/$v:/evidence" -e FLOW_HOME=/orfs-flow/flow \
  -e PHYSICAL_HOME=/morphcore/physical/soc_sky130hd -e PHYSICAL_RESULTS="$r" -e PHYSICAL_EVIDENCE=/evidence \
  --entrypoint /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad morphcore-orfs-agent:local \
  -threads 3 -no_init -exit /morphcore/physical/soc_sky130hd/check-final.tcl 2>&1 | tee "$p/evidence/$v/final-audit.log"
