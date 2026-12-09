set f $::env(FLOW_HOME)
set p /morphcore/physical/soc_sky130hd
set results /work/results/sky130hd/morphcore_soc/$::env(VARIANT)
set evidence /evidence
set stage $::env(CHECKPOINT)
read_liberty $f/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_db $results/$stage.odb
read_sdc $results/$::env(STAGE_SDC).sdc
source $f/platforms/sky130hd/setRC.tcl
if {[string match "6_*" $stage]} {
  set_propagated_clock [all_clocks]
  read_spef $results/6_final.spef
} else {
  if {[regexp {^[45]} $stage]} {set_propagated_clock [all_clocks]}
  if {[regexp {^5} $stage]} {estimate_parasitics -global_routing} else {estimate_parasitics -placement}
}
report_checks -path_delay max -sort_by_slack -group_path_count 500 -endpoint_path_count 1 -format json > $evidence/$stage-setup-paths.json
report_checks -path_delay max -sort_by_slack -group_path_count 12 -endpoint_path_count 1 -format full_clock_expanded > $evidence/$stage-setup-top12.rpt
report_checks -path_delay min -sort_by_slack -group_path_count 6 -endpoint_path_count 1 -format full_clock_expanded > $evidence/$stage-hold-top6.rpt
report_check_types -max_slew -max_capacitance -violators -digits 5 > $evidence/$stage-slew-cap.rpt
report_worst_slack -max -digits 5
report_worst_slack -min -digits 5
report_tns -max -digits 5
report_tns -min -digits 5
