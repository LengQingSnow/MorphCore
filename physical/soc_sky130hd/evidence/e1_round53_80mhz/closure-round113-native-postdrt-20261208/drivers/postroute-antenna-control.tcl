source /drivers/postroute-load.tcl
if {![design_is_routed]} {error "Antenna repair requires a fully routed branch"}
set prefix $::env(CLOSURE_PREFIX)
if {[info exists ::env(CLOSURE_NATIVE_WARMUP)]} {
  # Match the ORFS sequence in a single OpenROAD process for the control.
  closure_stage ${prefix}_warmup
  detailed_route -no_pin_access -droute_end_iter 0 -or_seed 0 -verbose 1 \
    -output_drc /closure/$prefix-warmup-drc.rpt
  set drc [detailed_route_num_drvs]
  set connected [design_is_routed]
  puts "NATIVE_WARMUP_RESULT DRC=$drc CONNECTED=$connected"
  if {!$connected} {error "The short routing control has disconnected nets"}
  closure_save $prefix-warmup
} else {
  closure_stage ${prefix}_baseline
  closure_antennas $prefix-before
}

set placements {}
foreach inst [$block getInsts] {
  dict set placements [$inst getName] [list [$inst getLocation] [$inst getOrient]]
}

# The jumper-only attempt on these detailed wires returned zero. Use the
# project's proven direct post-route invocation as a separate process.
set_global_routing_layer_adjustment met1-met5 0.5
closure_stage ${prefix}_diode
set added [repair_antennas -iterations 1]
puts "ANTENNA_DIODE_RESULT $added"
global_route -start_incremental
set ::env(FIX_ROW_POLARITY) 1
source $physical/align-row-power.tcl
global_connect
check_placement -verbose
global_route -end_incremental -congestion_report_file /closure/$prefix-eco-congestion.rpt

set fd [open /closure/$prefix-changed-instances.tsv w]
set dirty {}
set count 0
foreach inst [$block getInsts] {
  set name [$inst getName]
  set location [list [$inst getLocation] [$inst getOrient]]
  if {[dict exists $placements $name] && [dict get $placements $name] eq $location} {continue}
  incr count
  foreach pin [$inst getITerms] {
    set net [$pin getNet]
    if {$net eq "NULL" || [$net isSpecial]} {continue}
    dict set dirty [$net getName] $net
    puts $fd "$name\t[[$inst getMaster] getName]\t[$net getName]\t[$net getSigType]"
  }
}
close $fd
set missing 0
dict for {name net} $dirty {
  if {[llength [$net getITerms]] + [llength [$net getBTerms]] < 2} {continue}
  if {![llength [$net getGuides]]} {incr missing}
  set wire [$net getWire]
  if {$wire ne "NULL"} {odb::dbWire_destroy $wire}
}
puts "ANTENNA_ECO_EDITED instances=$count dirty=[dict size $dirty] missing_guides=$missing"
if {$missing} {error "Antenna ECO has missing guides"}
if {!$count && !$added} {error "The antenna repair did not change the design"}
write_guides /closure/$prefix-edited.guide
closure_save $prefix-edited
closure_stage ${prefix}_prepared
