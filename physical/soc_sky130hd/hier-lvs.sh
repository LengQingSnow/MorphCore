#!/usr/bin/env bash
set -euo pipefail
p=$(cd -- "$(dirname -- "$0")" && pwd)
root=$(cd -- "$p/../.." && pwd)
flow="$HOME/.local/share/morphcore/orfs_flow/flow"
v=${FLOW_VARIANT:-tt_10ns}
[[ "$v" =~ ^[a-zA-Z0-9_-]+$ ]] || exit 2
case "${1:-soc}" in
 probe) top=sram22_probe; n=1; work="$root/experiments/sram22_1k_finish/artifacts_rstb_local"; evidence="$p/evidence/lvs-probe";;
 soc) top=morphcore_soc; n=13; work="$p/artifacts"; evidence="$p/evidence/$v/hier-lvs";;
 *) exit 2;;
esac
mkdir -p "$evidence"
python3 "$p/hier_lvs.py" "$flow/platforms/sky130hd" "$evidence"
r="/work/results/sky130hd/$top/$v"
d=(docker run --rm --pull=never --network none --cpus=2 --memory=2500m -v "$work:/work:ro" -v "$flow:/flow:ro" -v "$evidence:/evidence" -w /evidence)
"${d[@]}" -i -e r="$r" --entrypoint /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad morphcore-orfs-agent:local -threads 2 -no_init -exit /dev/stdin <<'TCL' > "$evidence/write-cdl.log" 2>&1
read_db $::env(r)/6_final.odb
write_cdl -masters [list /flow/platforms/sky130hd/cdl/sky130hd.cdl /evidence/sram22-blackbox.cdl] /evidence/6_final.cdl
TCL
# Cadence CDL permits "/" before a subcircuit type. KLayout's SPICE reader
# treats it as a seventh pin. Keep the original and normalize that separator only.
cat "$evidence/6_final.cdl" "$flow/platforms/sky130hd/cdl/sky130hd.cdl" "$evidence/sram22-blackbox.cdl" > "$evidence/expected.raw.cdl"
python3 "$p/stdcell_cdl.py" "$evidence/expected.raw.cdl" "$evidence/expected.cdl"
"${d[@]}" -e QT_QPA_PLATFORM=offscreen --entrypoint klayout morphcore-orfs-agent:local -b -r /evidence/system-hier.lylvs \
 -rd in_gds="$r/6_final.gds" -rd cdl_file=/evidence/expected.cdl -rd report_file=/evidence/hier.lvsdb \
 -rd target_netlist=/evidence/extracted.cir -rd num_macros="$n" > "$evidence/hier.log" 2>&1
grep -F 'Congratulations! Netlists match.' "$evidence/hier.log"
