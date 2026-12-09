#!/usr/bin/env bash
set -euo pipefail

workspace=/mnt/c/Users/20474/Documents/Codex/2026-10-23/wo-x
root=/mnt/e/Workspace/OpenROAD/2_MorphCore
physical=$root/physical/soc_sky130hd
evidence=$physical/evidence/e1_round53_80mhz
flow=/home/openroad/.local/share/morphcore/orfs_flow/flow
route=$evidence/closure-round48-electrical-antenna-20261208/resume-from-round59-20261208
baseline=$evidence/closure-round48-acceptance-20261207
out=$evidence/closure-round113-acceptance-20261208
image=sha256:0cfbfb77d13dc430b7212390488871dbddd15a333d1d019ee88459b8dd09c3c9
pdk=/orfs-flow/flow/platforms/sky130hd
macro=/morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8

grep -Fxq 'CLOSURE_ROUTE_RESULT resume59 DRC=0 CONNECTED=1' "$route/resume-route.log"
grep -Fxq 'CLOSURE_ROUTE_RESUME first_project_round=60 native_end_iter=60' "$route/resume-route.log"
grep -E 'Start [0-9]+(th|st|nd|rd).*iteration\.' "$route/resume-route.log" | tail -n 1 | grep -q 'Start 53rd '
test -s "$route/resume59-routed.odb"
test -f "$route/resume59-drc.rpt-53.rpt"
! grep -q '^violation type:' "$route/resume59-drc.rpt-53.rpt"
grep '/6_final.sdc$' "$baseline/final-files.sha256" | sha256sum -c

mkdir "$out"
stage() { printf '%s\n' "$1" | tee "$out/stage.txt"; }
stage 'Archiving the round 113 routed checkpoint'
cp "$route/resume59-routed.odb" "$out/round113-drc0.odb"
cmp "$route/resume59-routed.odb" "$out/round113-drc0.odb"
sha256sum "$route/resume59-routed.odb" "$out/round113-drc0.odb" > "$out/round113-seed.sha256"
cp "$route/resume-route.log" "$out/router.log"
cp "$route/resume59-drc.rpt-53.rpt" "$out/router-drc.rpt"
printf '%s\n' 'DRT DRC=0 CONNECTED=1 PROJECT_ROUND=113 NATIVE_ROUND=53' > "$out/router-result.txt"
cp "$0" "$out/"
cp "$workspace"/{closure-fill-audit.tcl,closure-port-metal.py,probe-312-ports.py,closure-check-spef.tcl,closure-312-gates.py} "$out/"
cp "$baseline/klayout.lyt" "$out/"
cp "$baseline/6_final.sdc" "$out/clock.sdc"
cp "$baseline/6_final.sdc" "$out/6_final.sdc"

common=(--rm --pull=never --network none --cpus=2
  -v "$root:/morphcore:ro" -v "$flow:/orfs-flow/flow:ro" -v "$out:/verify")
ord=(docker run "${common[@]}" --memory=3500m --entrypoint /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad "$image" -no_init -threads 2 -exit)
klayout=(docker run "${common[@]}" --memory=3800m -e QT_QPA_PLATFORM=offscreen --entrypoint klayout "$image")
stage 'Exporting round 113 routed geometry'
cat > "$out/export-routed.tcl" <<'TCL'
read_db /verify/round113-drc0.odb
if {![design_is_routed]} {error "The round 113 routed seed is not connected"}
write_def /verify/routed.def
puts "ROUND113_DEF_EXPORTED"
TCL
"${ord[@]}" /verify/export-routed.tcl > "$out/export-routed.log" 2>&1
grep -Fx 'ROUND113_DEF_EXPORTED' "$out/export-routed.log"
python3 "$out/closure-port-metal.py" "$out/routed.def" "$out/port-patched.def" "$out/port-changes.json"
stage 'Adding filler and extracting final parasitics'
"${ord[@]}" /verify/closure-fill-audit.tcl > "$out/audit.log" 2>&1
grep -Fx 'FILL_AUDIT_FINISHED' "$out/audit.log"
stage 'Measuring 80 MHz timing and electrical checks'
"${ord[@]}" /verify/closure-check-spef.tcl > "$out/sta-spef.log" 2>&1
grep -Fx 'SPEF_STA_DONE' "$out/sta-spef.log"
stage 'Creating GDS and checking port landing'
"${klayout[@]}" -zz -rd design_name=morphcore_soc -rd in_def=/verify/6_final.def \
  -rd in_files="$pdk/gds/sky130_fd_sc_hd.gds $macro.gds" -rd seal_file= -rd out_file=/verify/6_final.gds \
  -rd tech_file=/verify/klayout.lyt -rd layer_map= -r /orfs-flow/flow/util/def2stream.py > "$out/stream.log" 2>&1
"${klayout[@]}" -b -r /verify/probe-312-ports.py -rd input_gds=/verify/6_final.gds \
  -rd output_json=/verify/port-label-metal.json > "$out/port-label-metal.log" 2>&1
sha256sum "$out"/6_final.{odb,def,gds,sdc,spef,v} > "$out/final-files.sha256"
stage 'Round 113 ready for independent checks'
