set p /orfs-flow/flow/platforms/sky130hd
set macro /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8
read_lef $p/lef/sky130_fd_sc_hd.tlef
read_lef $p/lef/sky130_fd_sc_hd_merged.lef
read_lef $macro.lef
read_liberty $p/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty ${macro}_tt_025C_1v80.lib
read_def /pilot/uart-joined.def
read_sdc /candidate/6_final.sdc
source $p/setRC.tcl
if {![design_is_routed]} {error "The UART geometry trial must retain signal connectivity"}
foreach net {VDD VSS} {
  if {![check_power_grid -net $net]} {error "Disconnected $net shapes"}
}
define_process_corner -ext_model_index 0 X
extract_parasitics -ext_model_file $p/rcx_patterns.rules
write_spef /pilot/uart-joined.spef
read_spef /pilot/uart-joined.spef
set_propagated_clock [all_clocks]
report_worst_slack -max -digits 6
report_tns -max -digits 6
report_worst_slack -min -digits 6
report_tns -min -digits 6
check_antennas -report_file /pilot/uart-joined-antenna.rpt
report_check_types -max_slew -max_capacitance -violators -digits 6 > /pilot/uart-joined-electrical.rpt
puts "UART_JOINED_PILOT_COMPLETE"
