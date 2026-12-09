set f /orfs-flow/flow/platforms/sky130hd
set p /morphcore/physical/soc_sky130hd
read_lef $f/lef/sky130_fd_sc_hd.tlef
read_lef $f/lef/sky130_fd_sc_hd_merged.lef
read_lef /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8.lef
read_liberty $f/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_def /verify/port-patched.def
read_sdc /verify/clock.sdc
source $f/setRC.tcl
set_propagated_clock [all_clocks]
if {![design_is_routed]} {error "Unrouted input to filler placement"}
foreach {power ground} {VPWR VGND VPB VNB vdd vss} {
  add_global_connection -net VDD -pin_pattern "^$power\$" -power
  add_global_connection -net VSS -pin_pattern "^$ground\$" -ground
}
filler_placement {sky130_fd_sc_hd__fill_1 sky130_fd_sc_hd__fill_2 sky130_fd_sc_hd__fill_4 sky130_fd_sc_hd__fill_8}
global_connect
check_placement -verbose
set ::env(FIX_ROW_POLARITY) 0
source $p/align-row-power.tcl
puts "FILL_VERIFY_CONNECTIVITY [design_is_routed]"
write_def /verify/6_final.def
write_db /verify/6_final.odb
set ignore {}
foreach lib [[ord::get_db] getLibs] {
  foreach master [$lib getMasters] {
    if {[regexp {^sky130_fd_sc_hd__(tap|fill|decap)} [$master getName]]} {lappend ignore [$master getName]}
  }
}
write_verilog -remove_cells $ignore /verify/6_final.v
define_process_corner -ext_model_index 0 X
extract_parasitics -ext_model_file $f/rcx_patterns.rules
write_spef /verify/6_final.spef
read_spef /verify/6_final.spef
set_propagated_clock [all_clocks]
report_worst_slack -max -digits 6
report_tns -max -digits 6
report_worst_slack -min -digits 6
report_tns -min -digits 6
check_setup -verbose > /verify/check-setup.rpt
report_check_types -max_slew -max_capacitance -violators -digits 6 > /verify/slew-cap-violators.rpt
check_antennas -report_file /verify/antenna.rpt
foreach net {VDD VSS} {
  puts "FILL_POWER $net [check_power_grid -net $net -error_file /verify/pg-$net.rpt]"
}
puts "FILL_AUDIT_FINISHED"
