read_db /checkpoint/drt_iter15.odb
set b [ord::get_db_block]
set target [$b findNet net14100]
set target_id [$target getId]
set pins [lsort [lmap p [$target getITerms] {list [[$p getInst] getName] [[$p getMTerm] getName]}]]
set guides [llength [$target getGuides]]
set box {1249000 733000 1256000 739000}
drt::check_drc -box $box -output_file /out/before-local.rpt
set in [open /out/before-local.rpt r]
set text [read $in]
close $in
if {![regexp {net:net11498 net:net14100|net:net14100 net:net11498} $text]} {error "Baseline DRC did not reproduce target short"}
set b [ord::get_db_block]
set target [$b findNet net14100]
# Replace just this physical wire in the in-memory copy.
odb::dbWire_destroy [$target getWire]
read_def -incremental /out/net14100.def
set b [ord::get_db_block]
set target [$b findNet net14100]
if {[$target getId] != $target_id || [$target getWire] eq "NULL"} {error "Target wire or net missing"}
if {$pins ne [lsort [lmap p [$target getITerms] {list [[$p getInst] getName] [[$p getMTerm] getName]}]]} {error "Target terminals changed"}
if {$guides != [llength [$target getGuides]]} {error "Target guides changed"}
puts "TARGET_TERMINALS_AND_GUIDES [llength $pins] $guides"
write_db /out/candidate-local.odb
drt::check_drc -box $box -output_file /out/after-local.rpt
write_def /out/after.def
puts "PATCH_TRIAL_COMPLETE"
