set f /orfs-flow/flow/platforms/sky130hd
read_liberty $f/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_db /verify/6_final.odb
read_sdc /verify/6_final.sdc
source $f/setRC.tcl
set_propagated_clock [all_clocks]
read_spef /verify/6_final.spef
report_worst_slack -max -digits 6
report_tns -max -digits 6
report_worst_slack -min -digits 6
report_tns -min -digits 6
report_check_types -max_slew -max_capacitance -violators -digits 6 > /verify/sta-slew-cap-violators.rpt
check_setup -verbose > /verify/sta-check-setup.rpt
puts "SPEF_STA_DONE"
