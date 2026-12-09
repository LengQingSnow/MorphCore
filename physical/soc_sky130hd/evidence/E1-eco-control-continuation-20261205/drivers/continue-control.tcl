set platform /orfs-flow/flow/platforms/sky130hd
read_liberty $platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_db /out/input/round-1.odb
read_sdc /baseline/clock.sdc
source $platform/setRC.tcl
set_propagated_clock [all_clocks]
set_routing_layers -signal met1-met5 -clock met3-met5
if {![design_is_routed]} {error "Input round 1 ODB failed connectivity"}
set b [ord::get_db_block]
set guided 0
foreach net [$b getNets] {
  if {[llength [$net getGuides]]} {incr guided}
}
puts "SESSION_REINITIALIZED previous_step_end=1 stored_guided_nets=$guided"
if {$guided != 69020} {error "Unexpected count of archived guides"}
set_debug_level DRT snapshot 1
set_debug_level DRT report 1
detailed_route_debug -snapshot_dir /out/snapshots
detailed_route -single_step_dr -output_drc /out/iteration-drc.rpt -drc_report_iter_step 1 -verbose 1
puts "SESSION_INITIALIZED"
flush stdout

for {set round 2} {$round <= 5} {incr round} {
  set iter [expr {$round - 2}]
  if {$iter == 0} {
    set step {5 0 3 8 16 16 0.95 3 1}
  } else {
    set step [list 5 [expr {-$iter}] 3 8 24 16 0.95 0 1]
  }
  puts "ROUND_BEGIN $round local_iteration=$iter args={$step}"
  flush stdout
  drt::step_dr {*}$step
  set count [detailed_route_num_drvs]
  set snapshot /out/snapshots/drt_iter${iter}.odb
  set report /out/iteration-drc.rpt-${iter}.rpt
  puts "ROUND_ROUTER_RETURNED $round $count"
  flush stdout
  if {![file exists $snapshot] || [file size $snapshot] < 100000000} {
    error "Missing ODB snapshot for round $round"
  }
  set decision [exec python3 -B /drivers/continue-audit.py $round $snapshot $count $report]
  puts "ROUND_AUDIT $round $decision"
  flush stdout
  if {$decision ne "continue"} {break}
}
drt::step_end
puts "SESSION_FINISHED drc=[detailed_route_num_drvs] connectivity=[design_is_routed]"
if {![design_is_routed]} {error "Final routing database failed connectivity"}
write_db /out/session-final.tmp.odb
file rename /out/session-final.tmp.odb /out/session-final.odb
