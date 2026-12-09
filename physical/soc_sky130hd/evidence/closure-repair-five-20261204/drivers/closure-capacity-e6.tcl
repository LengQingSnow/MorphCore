set base $::env(CLOSURE_BRANCH)
set stage $base/work/results/sky130hd/morphcore_soc/serial_m_rim_north_eco_10ns
set platform /orfs-flow/flow/platforms/sky130hd
read_liberty $platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_db $stage/5_1_grt.odb
read_sdc $stage/4_cts.sdc
source $platform/setRC.tcl
set_propagated_clock [all_clocks]
set block [ord::get_db_block]
set old_guides 0
foreach net [$block getNets] {
  foreach guide [$net getGuides] {odb::dbGuide_destroy $guide; incr old_guides}
}
if {!$old_guides} {error "Expected guides in the E0 GRT checkpoint"}
set_routing_layers -signal met1-met5 -clock met3-met5
set_global_routing_layer_adjustment met1-met5 0.0
foreach layer {met1 met2} {
  set_global_routing_region_adjustment {1000 500 1100 600} -layer $layer -adjustment 0.10
}
puts "CLOSURE_E6_REGION 1000 500 1100 600 MET1_MET2_RESERVE 0.10"
global_route -congestion_iterations 120 -congestion_report_file $base/congestion.rpt -verbose
estimate_parasitics -global_routing
report_worst_slack -max -digits 6
report_worst_slack -min -digits 6
report_tns -max -digits 6
report_tns -min -digits 6
write_guides $stage/route.guide
write_db $stage/e6-grt.odb
file rename -force -- $stage/e6-grt.odb $stage/5_1_grt.odb
