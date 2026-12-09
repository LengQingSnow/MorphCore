source /drivers/postroute-load.tcl
if {![design_is_routed]} {error "Expected a connected routed input"}
set prefix $::env(CLOSURE_PREFIX)
set spef $::env(CLOSURE_SPEF)
read_spef $spef
closure_stage ${prefix}_baseline
closure_measures $prefix-before

set placements {}
foreach inst [$block getInsts] {
  dict set placements [$inst getName] [list [$inst getLocation] [$inst getOrient] [[$inst getMaster] getName]]
}

# Initialize global routing for incremental routing, keeping the existing
# detailed dbWires. The resizer starts from the archived post-route SPEF.
closure_stage ${prefix}_global_seed
global_route -congestion_iterations 120 -congestion_report_file /closure/$prefix-seed-congestion.rpt
set_propagated_clock [all_clocks]
read_spef $spef

closure_stage ${prefix}_resize
global_route -start_incremental
if {[info exists ::env(CLOSURE_DRIVER_OVERRIDES)]} {
  source $::env(CLOSURE_DRIVER_OVERRIDES)
}
if {$::env(CLOSURE_NEAR_SRAM)} {
  source /drivers/postroute-near-sram.tcl
  puts "ECO_SRAM_BUFFER_COUNT [repair_sram_slew /closure/$prefix-before-electrical.rpt $block]"
}
repair_design -max_wire_length 10000 -slew_margin 10 -cap_margin 10 -verbose
closure_measures $prefix-after-sizing
if {$::env(CLOSURE_MANUAL_DIODE)} {
  source /drivers/postroute-add-diodes.tcl
  add_targeted_diodes /closure/$prefix-diode-targets.tsv $block
}
foreach {power ground} {VPWR VGND VPB VNB vdd vss} {
  add_global_connection -net VDD -pin_pattern "^$power\$" -power
  add_global_connection -net VSS -pin_pattern "^$ground\$" -ground
}
set displacement [expr {$::env(CLOSURE_MANUAL_DIODE) ? {80 80} : {25 30}}]
if {[info exists ::env(CLOSURE_MAX_DISPLACEMENT)]} {
  set displacement $::env(CLOSURE_MAX_DISPLACEMENT)
}
detailed_placement -incremental -use_diamond_legalizer -max_displacement $displacement
set ::env(FIX_ROW_POLARITY) 1
source $physical/align-row-power.tcl
global_connect
check_placement -verbose
global_route -end_incremental -congestion_report_file /closure/$prefix-eco-congestion.rpt

set changed 0
set dirty {}
foreach inst [$block getInsts] {
  set name [$inst getName]
  set location [list [$inst getLocation] [$inst getOrient] [[$inst getMaster] getName]]
  if {[dict exists $placements $name] && [dict get $placements $name] eq $location} {continue}
  incr changed
  foreach pin [$inst getITerms] {
    set net [$pin getNet]
    if {$net eq "NULL" || [$net isSpecial]} {continue}
    dict set dirty [$net getName] $net
  }
}
set fd [open /closure/$prefix-dirty-nets.txt w]
set removed 0
set guide_missing {}
dict for {name net} $dirty {
  if {[llength [$net getITerms]] + [llength [$net getBTerms]] < 2} {continue}
  puts $fd $name
  if {![llength [$net getGuides]]} {lappend guide_missing $name}
  set wire [$net getWire]
  if {$wire ne "NULL"} {
    odb::dbWire_destroy $wire
    incr removed
  }
}
close $fd
puts "ELECTRICAL_ECO_EDITED instances=$changed dirty=[dict size $dirty] removed_existing_wires=$removed missing_guides=[llength $guide_missing]"
if {[llength $guide_missing]} {error "ECO routing guides missing: [lrange $guide_missing 0 9]"}
if {!$changed} {error "The resizer did not change any instances"}
write_guides /closure/$prefix-edited.guide
closure_save $prefix-edited
closure_stage ${prefix}_prepared
