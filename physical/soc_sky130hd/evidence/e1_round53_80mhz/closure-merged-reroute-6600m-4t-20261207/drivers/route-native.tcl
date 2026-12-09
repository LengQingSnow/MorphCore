# Source from prepare-route.tcl so the live global-route Jumper state is retained.
file mkdir $out/snapshots
set_debug_level DRT snapshot 1
detailed_route_debug -snapshot_dir $out/snapshots
puts "CLOSURE_DRT_START native_limit=64 cumulative_limit=120"
flush stdout
detailed_route -output_drc $out/route-drc.rpt -drc_report_iter_step 1 -droute_end_iter 64 -or_seed 0 -verbose 1
puts "CLOSURE_NATIVE_RESULT [detailed_route_num_drvs] [design_is_routed]"
write_db $out/native-final.tmp.odb
file rename $out/native-final.tmp.odb $out/native-final.odb
puts "CLOSURE_NATIVE_CHECKPOINT_SAVED"
