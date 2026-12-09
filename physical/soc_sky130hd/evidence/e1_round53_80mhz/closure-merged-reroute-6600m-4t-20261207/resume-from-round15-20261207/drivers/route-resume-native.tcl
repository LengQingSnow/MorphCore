file mkdir $out/snapshots
set_debug_level DRT snapshot 1
detailed_route_debug -snapshot_dir $out/snapshots
set first $::env(MORPHCORE_START_ROUND)
puts "RESUMED_DRT_START first_project_round=$first droute_end_iter=64 total_limit=120"
flush stdout
detailed_route -no_pin_access -output_drc $out/route-drc.rpt -drc_report_iter_step 1 -droute_end_iter 64 -or_seed 0 -verbose 1
puts "CLOSURE_NATIVE_RESULT [detailed_route_num_drvs] [design_is_routed]"
write_db $out/native-final.tmp.odb
file rename $out/native-final.tmp.odb $out/native-final.odb
