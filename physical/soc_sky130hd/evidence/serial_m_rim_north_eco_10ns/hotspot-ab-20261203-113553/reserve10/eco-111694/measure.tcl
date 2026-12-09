set root /morphcore/physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/hotspot-ab-20261203-113553/reserve10
set prior $root/eco-two-drivers/trial2
set flow /orfs-flow/flow
set mode $::env(CASE_NAME)
set net _055288_
set driver _111694_
proc binary_equal {a b} {
    foreach file [list $a $b] {
        set f [open $file rb]; lappend texts [read $f]; close $f
    }
    return [expr {[lindex $texts 0] eq [lindex $texts 1]}]
}
proc readfile {p} {set f [open $p r]; set text [read $f]; close $f; return $text}
proc snapshot {b} {
    set s [dict create]
    foreach i [$b getInsts] {dict set s [$i getName] [list [[$i getMaster] getName] [$i getLocation] [$i getOrient]]}
    return $s
}
proc pinlist {n} {
    return [lsort [lmap p [$n getITerms] {list [[$p getInst] getName] [[$p getMTerm] getName]}]]
}
proc measure {stage} {
    global net driver b
    set dir /out/$stage
    file mkdir $dir
    puts "STAGE $stage"
    set n [$b findNet $net]
    puts "NET $net pins=[pinlist $n] master=[[[$b findInst $driver] getMaster] getName]"
    report_net $net -digits 6 > $dir/target.net
    report_check_types -net [get_nets $net] -max_slew -max_capacitance -max_count 16 -digits 6 > $dir/target.limits
    report_check_types -max_slew -max_capacitance -violators -digits 6 > $dir/slew-cap.rpt
    report_checks -path_delay max -digits 6 > $dir/worst-setup.rpt
    report_checks -path_delay min -digits 6 > $dir/worst-hold.rpt
    report_worst_slack -max -digits 6
    report_worst_slack -min -digits 6
    report_tns -max -digits 6
    report_tns -min -digits 6
}
if {[string match "route-live*" $mode] || [string match "drive-live*" $mode]} {
    source $root/eco-111694/rebuild.tcl
} else {
    read_liberty $flow/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
    read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
    read_db $prior/guides.odb
    read_sdc /input/4_cts.sdc
    source $flow/platforms/sky130hd/setRC.tcl
    set_propagated_clock [all_clocks]
    set_global_routing_layer_adjustment met1-met5 0.0
    set_routing_layers -clock met3-met5
    set_routing_layers -signal met1-met5
    foreach l {met1 met2} {set_global_routing_region_adjustment {1000 500 1200 700} -layer $l -adjustment 0.10}
    read_global_route_segments $prior/segments.txt
    estimate_parasitics -global_routing
}
set net _055288_
set driver _111694_
set b [ord::get_db_block]
set orig [snapshot $b]
set inst [$b findInst $driver]
set pin [$inst findITerm Y]
set n [$pin getNet]
if {[$n getName] ne $net} {error "Unexpected net at target"}
set orig_pins [pinlist $n]
measure before
foreach report {slew-cap.rpt worst-setup.rpt worst-hold.rpt} {
    if {![binary_equal /out/before/$report $prior/after/$report]} {error "Saved two-gate baseline differs: $report"}
}
puts "VERIFIED_PARENT_REPORTS"
global_route -start_incremental
if {[string match "route-live*" $mode]} {
    # FastRoute compares final GCell pins. Use two updates to force a new route for this net alone.
    set leaf [[$b findInst _111902_] findITerm A2]
    if {[$leaf getNet] ne $n} {error "Unexpected sink net"}
    $leaf disconnect
    global_route -end_incremental -congestion_iterations 120 -verbose
    global_route -start_incremental
    $leaf connect $n
} elseif {[string match "route*" $mode]} {
    # Reconnect the same output to the same net to trigger the router's net-change listener.
    # The logical terminals and physical instances are checked again before accepting the result.
    $pin disconnect
    $pin connect $n
} else {
    source $root/eco-111694/drive.tcl
}
if {[pinlist $n] ne $orig_pins} {error "Target connections changed"}
global_route -end_incremental -congestion_iterations 120 -congestion_report_file /out/congestion.rpt -verbose
estimate_parasitics -global_routing
measure after
set now [snapshot $b]
if {[dict size $orig] != [dict size $now]} {error "Instance count changed"}
set changed {}
dict for {name previous} $orig {if {[dict get $now $name] ne $previous} {lappend changed $name}}
puts "CHANGED_INSTANCES [llength $changed] $changed"
if {[string match "route*" $mode] && [llength $changed]} {error "Route-only trial moved instances"}
if {[string match "drive*" $mode] && $changed ne $driver} {error "Expected one changed driver"}
write_global_route_segments /out/segments.txt
write_guides /out/route.guide
write_db /out/guides.odb
set grid_script [readfile [file join [file dirname $root] measure.tcl]]
set pos [string first {set gc [$b getGCellGrid]} $grid_script]
if {$pos < 0} {error "Missing grid export"}
eval [string range $grid_script $pos end]
puts "LOCAL_ECO_COMPLETE"
