read_db /out/candidate-local.odb
set b [ord::get_db_block]
set n [$b findNet net14100]
puts "NET_TERMINALS [lsort [lmap p [$n getITerms] {list [[$p getInst] getName] [[$p getMTerm] getName]}]]"
puts "GUIDES [llength [$n getGuides]]"
puts "ROUTED [design_is_routed]"
drt::check_drc -box {1249000 733000 1256000 739000} -output_file /out/after-local.rpt
write_def /out/after.def
puts "PATCH_TRIAL_COMPLETE"
