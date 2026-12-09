source /drivers/postroute-load.tcl
set max_passes $::env(CLOSURE_ANTENNA_PASSES)
set route_iterations $::env(CLOSURE_DRT_ITERATIONS)
set start_pass 1
if {[info exists ::env(CLOSURE_START_PASS)]} {set start_pass $::env(CLOSURE_START_PASS)}
set_global_routing_layer_adjustment met1-met5 0.5
set_debug_level DRT snapshot 1

proc connect_antenna_power {} {
  foreach {power ground} {VPWR VGND VPB VNB vdd vss} {
    add_global_connection -net VDD -pin_pattern "^$power\$" -power
    add_global_connection -net VSS -pin_pattern "^$ground\$" -ground
  }
  global_connect
}

set unrouted 0
foreach net [$block getNets] {
  if {[$net isSpecial] || [llength [$net getITerms]] + [llength [$net getBTerms]] < 2} {continue}
  if {[$net getWire] eq "NULL"} {incr unrouted}
}
puts "POSTDRT_INPUT pass=$start_pass unrouted_nets=$unrouted antenna_pass_limit=$max_passes detail_iteration_limit=$route_iterations"

set remaining -1
set drc -1
for {set pass $start_pass} {$pass <= $max_passes} {incr pass} {
  set pass_name [format "pass-%02d" $pass]
  # The input is already saved after native repair for the first pass here.
  if {$pass > $start_pass} {
    closure_stage ${pass_name}_native_repair
    set added [repair_antennas sky130_fd_sc_hd__diode_2 -diode_only -iterations 1]
    puts "POSTDRT_NATIVE pass=$pass added=$added"
    connect_antenna_power
    closure_save ${pass_name}-after-native
  }
  set folder /closure/snapshots/$pass_name
  file mkdir $folder
  detailed_route_debug -snapshot_dir $folder
  closure_stage ${pass_name}_detail
  detailed_route -output_drc /closure/${pass_name}-drc.rpt -drc_report_iter_step 1 \
    -droute_end_iter $route_iterations -or_seed 0 -verbose 1
  set drc [detailed_route_num_drvs]
  set connected [design_is_routed]
  closure_save ${pass_name}-routed
  closure_antennas $pass_name
  set remaining [ant::antenna_violation_count]
  puts "POSTDRT_PASS_RESULT pass=$pass drc=$drc antenna=$remaining connected=$connected"
  flush stdout
  if {!$connected} {error "Routed pass $pass has disconnected signal nets"}
  if {$remaining == 0} {break}
}

closure_stage extract_final
closure_extract postdrt-final
closure_measures postdrt-final
set all_power_connected 1
foreach net {VDD VSS} {
  if {[catch {check_power_grid -net $net -error_file /closure/postdrt-final-power-$net.rpt} result]} {
    puts "POSTDRT_POWER net=$net passed=0 detail=$result"
    set all_power_connected 0
  } else {
    puts "POSTDRT_POWER net=$net passed=$result"
    if {!$result} {set all_power_connected 0}
  }
}
closure_save postdrt-final
puts "POSTDRT_FINAL drc=$drc antenna=$remaining signal_connected=[design_is_routed] power_checks_passed=$all_power_connected"
closure_stage measured
