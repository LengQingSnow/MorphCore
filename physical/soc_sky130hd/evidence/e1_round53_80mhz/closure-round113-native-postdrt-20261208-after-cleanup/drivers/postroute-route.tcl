source /drivers/postroute-load.tcl
set prefix $::env(CLOSURE_PREFIX)
set iterations $::env(CLOSURE_DRT_ITERATIONS)
set retained 0
set unrouted 0
foreach net [$block getNets] {
  if {[$net isSpecial] || [llength [$net getITerms]] + [llength [$net getBTerms]] < 2} {continue}
  if {[$net getWire] eq "NULL"} {
    incr unrouted
  } else {
    incr retained
  }
}
puts "CLOSURE_ROUTE_INPUT $prefix retained=$retained unrouted=$unrouted"
set routing_flags {}
if {[info exists ::env(CLOSURE_RESUME_ROUND)]} {
  if {$unrouted || ![design_is_routed]} {error "Expected a connected checkpoint for resumed routing"}
  lappend routing_flags -no_pin_access
  puts "CLOSURE_ROUTE_RESUME first_project_round=$::env(CLOSURE_RESUME_ROUND) native_end_iter=$iterations"
}
closure_stage ${prefix}_detail
set snapshot /closure/$prefix-snapshots
file mkdir $snapshot
set_debug_level DRT snapshot 1
detailed_route_debug -snapshot_dir $snapshot
detailed_route {*}$routing_flags -output_drc /closure/$prefix-drc.rpt -drc_report_iter_step 1 \
  -droute_end_iter $iterations -or_seed 0 -verbose 1
set drc [detailed_route_num_drvs]
set connected [design_is_routed]
puts "CLOSURE_ROUTE_RESULT $prefix DRC=$drc CONNECTED=$connected"
closure_save $prefix-routed
if {!$connected} {error "The detailed ECO has disconnected nets. Saved for diagnosis."}

closure_stage ${prefix}_extract
closure_extract $prefix-routed
closure_measures $prefix-routed
closure_antennas $prefix-routed
foreach net {VDD VSS} {
  set connected [check_power_grid -net $net -error_file /closure/$prefix-power-$net.rpt]
  puts "CLOSURE_POWER $net $connected"
  if {!$connected} {error "The detailed ECO disconnected $net"}
}
closure_stage ${prefix}_measured
