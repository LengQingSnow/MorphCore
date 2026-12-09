set platform /orfs-flow/flow/platforms/sky130hd
read_liberty $platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_db /checkpoint/round-53.odb
read_sdc /checkpoint/clock.sdc
source $platform/setRC.tcl
set_propagated_clock [all_clocks]
set_routing_layers -signal met1-met5 -clock met3-met5
set b [ord::get_db_block]
puts "CONTROL_ODB_LOADED connectivity=[design_is_routed]"
# Round-trip existing guides to reproduce the prior incremental entry, while
# preserving the archived netlist, placement and all detailed wires.
proc snapshots {b} {
  set result {}
  set routed 0
  set guides 0
  foreach net [$b getNets] {
    if {[$net getWire] ne "NULL"} {incr routed}
    if {[llength [$net getGuides]]} {incr guides}
  }
  return [list [llength [$b getInsts]] $routed $guides]
}
set before [snapshots $b]
write_guides /out/control-before.guide
read_guides /out/control-before.guide
set after [snapshots $b]
puts "CONTROL_COUNTS_BEFORE $before"
puts "CONTROL_COUNTS_AFTER $after"
if {[lrange $before 0 1] ne [lrange $after 0 1]} {error "Guide import changed the instance or wire count"}
write_guides /out/control-after.guide
set_debug_level DRT report 1
puts "CONTROL_LIMIT_ONE_STEP"
flush stdout
detailed_route -single_step_dr -output_drc /out/control-drc.rpt -drc_report_iter_step 1 -verbose 1
puts "CONTROL_DRT_INITIALIZED"
flush stdout
drt::step_dr 5 0 3 8 16 16 0.95 3 1
puts "CONTROL_STEP_RETURNED drv=[detailed_route_num_drvs]"
drt::step_end
puts "CONTROL_CONNECTIVITY [design_is_routed]"
puts "CONTROL_FINAL_DRC [detailed_route_num_drvs]"
write_db /out/control.odb
puts "CONTROL_STEP_SAVED"
