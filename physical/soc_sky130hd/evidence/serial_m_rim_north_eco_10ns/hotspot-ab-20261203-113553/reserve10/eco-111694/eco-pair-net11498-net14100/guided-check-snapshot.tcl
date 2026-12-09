set out /out/guided-a-20261204
set snap $::env(GUIDED_SNAPSHOT)
if {![regexp {^drt_iter[0-9]+\.odb$} $snap]} {error "Unexpected snapshot path"}
read_db $out/steps/snapshots/$snap
puts "ROUTED [design_is_routed]"
drt::check_drc -box {1244800 721400 1249400 723100} -output_file $out/$snap-a.rpt
drt::check_drc -box {1249000 733000 1256000 739000} -output_file $out/$snap-net14100.rpt
write_def /tmp/guided-after.def
exec python3 /out/guided-compare-def.py /out/after-upper.def /tmp/guided-after.def $out/$snap-wires.json
puts "GUIDED_SNAPSHOT_AUDIT_COMPLETE $snap"
