set f /orfs-flow/flow/platforms/sky130hd
read_lef $f/lef/sky130_fd_sc_hd.tlef
read_lef $f/lef/sky130_fd_sc_hd_merged.lef
read_lef /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8.lef
read_liberty $f/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_def /closure/merged.def
read_sdc /closure/clock.sdc
source $f/setRC.tcl
set_propagated_clock [all_clocks]
set_routing_layers -signal met1-met5 -clock met3-met5
set b [ord::get_db_block]
set removed 0
foreach net [$b getNets] {
  if {[$net isSpecial]} {continue}
  set wire [$net getWire]
  if {$wire ne "NULL"} {
    odb::dbWire_destroy $wire
    incr removed
  }
}
set_global_routing_layer_adjustment met1-met5 0.0
foreach {power ground} {VPWR VGND VPB VNB vdd vss} {
  add_global_connection -net VDD -pin_pattern "^$power\$" -power
  add_global_connection -net VSS -pin_pattern "^$ground\$" -ground
}
puts "CLOSURE_FULL_GRT_START"
flush stdout
global_route -congestion_iterations 120 -congestion_report_file /closure/congestion.rpt -verbose
write_db /closure/grt-before-extra-antenna.odb
repair_antennas -iterations 2 -ratio_margin 5
global_connect
write_guides /closure/full-route.guide
set guided 0
foreach net [$b getNets] {
  if {![$net isSpecial] && [llength [$net getGuides]]} {incr guided}
}
if {$guided<50000} {error "Full route setup has insufficient guides: $guided"}
puts "DRT_PREP guided=$guided stale_signal_wires_removed=$removed"
file mkdir /closure/snapshots
set_debug_level DRT snapshot 1
detailed_route_debug -snapshot_dir /closure/snapshots
write_db /closure/detailed-input.odb
puts "CLOSURE_DRT_START"
flush stdout
detailed_route -output_drc /closure/route-drc.rpt -drc_report_iter_step 1 -droute_end_iter 90 -or_seed 0 -verbose 1
puts "CLOSURE_DRT_RESULT DRC=[detailed_route_num_drvs] CONNECTED=[design_is_routed]"
write_db /closure/routed.odb
check_antennas -report_file /closure/antenna.rpt
puts "CLOSURE_DRT_FINISH"
