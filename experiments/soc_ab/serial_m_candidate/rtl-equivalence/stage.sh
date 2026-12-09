#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../../.." && pwd)
p="$root/physical/soc_sky130hd"; v=serial_m_rim_north_10ns
flow="$HOME/.local/share/morphcore/orfs_flow/flow"
work=${MORPH_LEC_WORK:-$HOME/projects/morphcore-ibex/soc-timing/serial_m/front-proof}
mkdir -p "$work" "$here/results"
args=(docker run --rm --ulimit core=0 --pull=never --network none --cpus=1 --memory=850m --memory-swap=850m --user "$(id -u):$(id -g)"
 -v "$work:/work" -v "$here:/case:ro" -v "$root:/project:ro" -v "$flow:/orfs-flow/flow:ro"
 -v "$p/artifacts/results/sky130hd/morphcore_soc/$v:/physical:ro" -v "$p/artifacts/objects/sky130hd/morphcore_soc/$v/lib:/libdata:ro"
 -e PATH=/OpenROAD-flow-scripts/tools/install/yosys/bin:/usr/local/bin:/usr/bin:/bin -w /work --entrypoint bash morphcore-orfs-agent:local)
case "$1" in
fsm) "${args[@]}" -ec 'yosys -Q -T -ql fsm.log /case/fsm.ys >/dev/null 2>&1 || { tail -20 fsm.log; exit 1; }; python3 /case/check-fsm.py' | tee "$here/results/fsm.log";;
fsm-gates) "${args[@]}" -ec 'python3 /case/map-check.py && python3 /case/verify-map.py /work' | tee "$here/results/fsm-gates.log";;
front) "${args[@]}" -ec 'yosys -Q -T -ql fsm-capture.log /case/capture.ys || { tail -10 fsm-capture.log; exit 1; }; python3 /case/compare-state.py' | tee "$here/results/fsm-extraction.log";;
dff) "${args[@]}" -ec 'python3 /case/check-dff.py' | tee "$here/results/dff.log";;
esac
