set platform /orfs-flow/flow/platforms/sky130hd
read_liberty $platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_db /out/input/round-1.odb
read_sdc /baseline/clock.sdc
source $platform/setRC.tcl
set_propagated_clock [all_clocks]
set_routing_layers -signal met1-met5 -clock met3-met5
if {![design_is_routed]} {error "Input ODB failed connectivity"}
set b [ord::get_db_block]
set wires 0
set guides 0
set missing 0
foreach n [$b getNets] {
  if {[$n getWire] ne "NULL"} {incr wires}
  if {[llength [$n getGuides]] != 0} {
    incr guides
    if {[$n getWire] eq "NULL"} {incr missing}
  }
}
puts "NATIVE_REINITIALIZED source=round-1 wires=$wires guides=$guides guided_without_wire=$missing connectivity=1"
if {$wires != 69020 || $guides != 69020 || $missing != 0} {
  error "The routed input does not have complete wire and guide coverage"
}
set_debug_level DRT snapshot 1
set_debug_level DRT report 1
detailed_route_debug -snapshot_dir /out/native-snapshots
# Iterations 0 through 2 from an ODB with existing detailed wires.
detailed_route -output_drc /out/native-drc.rpt -drc_report_iter_step 1 -droute_end_iter 2 -verbose 1
set count [detailed_route_num_drvs]
set connectivity [design_is_routed]
puts "NATIVE_FINAL drc=$count connectivity=$connectivity"
if {!$connectivity} {error "Final routing database failed connectivity"}
write_db /out/native-final.tmp.odb
file rename /out/native-final.tmp.odb /out/native-final.odb
