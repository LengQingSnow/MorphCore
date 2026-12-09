proc save_state {block} {
    set s [dict create]
    foreach i [$block getInsts] {dict set s [$i getName] [list [[$i getMaster] getName] [$i getOrient] [$i getLocation]]}
    return $s
}
proc target_checks {stage} {
    foreach net {_047259_ _032020_} {
        report_check_types -net [get_nets $net] -max_slew -max_capacitance -max_count 16 -digits 6 > /out/$stage/$net.limits
    }
}
target_checks before
set orig [save_state $b]
global_route -start_incremental
foreach {name old new} {_101881_ 1 2 _084954_ 2 4} {
    set i [$b findInst $name]
    if {[[$i getMaster] getName] ne "sky130_fd_sc_hd__nor2_$old"} {error "Unexpected master at $name"}
    replace_cell $name sky130_fd_sc_hd__nor2_$new
    if {[[$i getMaster] getName] ne "sky130_fd_sc_hd__nor2_$new"} {error "Replacement failed at $name"}
}
detailed_placement -incremental -max_displacement {15 15}
set ::env(FIX_ROW_POLARITY) 0
source /morphcore/physical/soc_sky130hd/align-row-power.tcl
if {$mismatches} {error "Row polarity mismatch after legalization"}
check_placement -verbose
set now [save_state $b]
if {[dict size $orig] != [dict size $now]} {error "Unexpected addition/removal of instances"}
set fp [open /out/changed-instances.txt w]
set edits 0
dict for {name prev} $orig {
    set post [dict get $now $name]
    if {$prev ne $post} {
        puts $fp "$name $prev -> $post"
        incr edits
    }
    if {[lindex $prev 0] ne [lindex $post 0] && $name ni {_101881_ _084954_}} {error "Unexpected resized cell $name"}
}
close $fp
puts "INSTANCE_DIFF $edits"
global_route -end_incremental -congestion_iterations 120 -congestion_report_file /out/congestion-eco.rpt -verbose
estimate_parasitics -global_routing
collect after
target_checks after
report_checks -path_delay max -digits 6 > /out/after/worst-setup.rpt
report_checks -path_delay min -digits 6 > /out/after/worst-hold.rpt
write_global_route_segments /out/segments.txt
write_guides /out/route.guide
write_db /out/guides.odb
puts "LOCAL_ECO_COMPLETE"
