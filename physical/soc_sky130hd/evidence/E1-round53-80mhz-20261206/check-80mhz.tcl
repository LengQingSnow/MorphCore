set platform /orfs-flow/flow/platforms/sky130hd
read_liberty $platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_db /out/round-53.odb
read_sdc /out/clock-80mhz.sdc
source $platform/setRC.tcl
set_propagated_clock [all_clocks]
report_clock_properties [all_clocks]
if {![design_is_routed]} {error "ODB connectivity failed"}
puts "TRIAL_CONNECTIVITY 1"
define_process_corner -ext_model_index 0 X
extract_parasitics -ext_model_file $platform/rcx_patterns.rules
write_spef /out/round-53.spef
read_spef /out/round-53.spef
report_worst_slack -max -digits 6
report_tns -max -digits 6
report_worst_slack -min -digits 6
report_tns -min -digits 6
report_checks -path_delay max -group_path_count 1 -endpoint_path_count 1 -format full_clock_expanded -digits 6 > /out/setup-80mhz.rpt
report_checks -path_delay min -group_path_count 1 -endpoint_path_count 1 -format full_clock_expanded -digits 6 > /out/hold-80mhz.rpt
puts "TRIAL_STA_DONE"
