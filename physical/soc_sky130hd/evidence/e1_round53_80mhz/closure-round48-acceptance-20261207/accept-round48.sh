#!/usr/bin/env bash
set -euo pipefail

root=/mnt/e/Workspace/OpenROAD/2_MorphCore
workspace=/mnt/c/Users/20474/Documents/Codex/2026-10-23/wo-x
physical=$root/physical/soc_sky130hd
evidence=$physical/evidence/e1_round53_80mhz
route=$evidence/closure-merged-reroute-6600m-4t-20261207/resume-from-round15-20261207
base=$evidence/closure-lvs-signal-120r-20261206-retry2
flow=/home/openroad/.local/share/morphcore/orfs_flow/flow
image=sha256:0cfbfb77d13dc430b7212390488871dbddd15a333d1d019ee88459b8dd09c3c9
out=$evidence/closure-round48-acceptance-20261207
pdk=/orfs-flow/flow/platforms/sky130hd
macro=/morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8
sha=b10922aa75e6a0fdad3d5c9cc5288045402909c3721640978a3b59b8fac9193c

mkdir "$out"
cp "$0" "$out/"
cp "$workspace"/{closure-fill-audit.tcl,closure-port-metal.py,probe-312-ports.py,closure-check-spef.tcl,closure-312-gates.py} "$out/"
cp "$evidence"/closure-pdn-final/klayout.lyt "$out/"
cp "$base/clock.sdc" "$out/clock.sdc"
cp "$base/clock.sdc" "$out/6_final.sdc"
printf '%s  %s\n' "$sha" "$route/native-final.odb" | sha256sum -c - > "$out/input-check.log"
grep -Fx 'CLOSURE_NATIVE_RESULT 0 1' "$route/detail.log"
printf '%s\n' 'DRT DRC=0 CONNECTED=1 PROJECT_ROUND=48' > "$out/router-result.txt"

stage() { printf '%s\n' "$1" | tee "$out/stage.txt"; }
common=(--rm --pull=never --network none --cpus=2
  -v "$root:/morphcore:ro" -v "$flow:/orfs-flow/flow:ro" -v "$out:/verify" -v "$route:/route:ro")
ord=(docker run "${common[@]}" --memory=3500m --entrypoint /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad "$image" -no_init -threads 2 -exit)
klayout=(docker run "${common[@]}" --memory=3800m -e QT_QPA_PLATFORM=offscreen --entrypoint klayout "$image")
stage 'Exporting round 48'
cat > "$out/export-routed.tcl" <<'TCL'
read_db /route/native-final.odb
if {![design_is_routed]} {error "The round 48 routed seed is not connected"}
write_def /verify/routed.def
puts "ROUND48_DEF_EXPORTED"
TCL
"${ord[@]}" /verify/export-routed.tcl > "$out/export-routed.log" 2>&1
python3 "$out/closure-port-metal.py" "$out/routed.def" "$out/port-patched.def" "$out/port-changes.json"
stage 'Adding filler and extracting post-route SPEF'
"${ord[@]}" /verify/closure-fill-audit.tcl > "$out/audit.log" 2>&1
grep -Fx 'FILL_AUDIT_FINISHED' "$out/audit.log"
stage 'Measuring 80 MHz STA in a fresh OpenROAD process'
"${ord[@]}" /verify/closure-check-spef.tcl > "$out/sta-spef.log" 2>&1
grep -Fx 'SPEF_STA_DONE' "$out/sta-spef.log"
stage 'Creating GDS and checking port landing'
"${klayout[@]}" -zz -rd design_name=morphcore_soc -rd in_def=/verify/6_final.def \
  -rd in_files="$pdk/gds/sky130_fd_sc_hd.gds $macro.gds" -rd seal_file= -rd out_file=/verify/6_final.gds \
  -rd tech_file=/verify/klayout.lyt -rd layer_map= -r /orfs-flow/flow/util/def2stream.py > "$out/stream.log" 2>&1
"${klayout[@]}" -b -r /verify/probe-312-ports.py -rd input_gds=/verify/6_final.gds \
  -rd output_json=/verify/port-label-metal.json > "$out/port-label-metal.log" 2>&1
sha256sum "$out"/6_final.{odb,def,gds,sdc,spef,v} > "$out/final-files.sha256"
stage 'Round 48 initial checks finished'
