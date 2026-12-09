set base /overnight
set platform /orfs-flow/flow/platforms/sky130hd
set stage $base/work/results/sky130hd/morphcore_soc/serial_m_rim_north_eco_10ns
read_liberty $platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_db $stage/5_1_grt.odb
read_sdc $stage/4_cts.sdc
source $platform/setRC.tcl
set_propagated_clock [all_clocks]
set_routing_layers -signal met1-met5 -clock met3-met5
file mkdir $base/native/snapshots
set_debug_level DRT snapshot 1
detailed_route_debug -snapshot_dir $base/native/snapshots
puts "OVERNIGHT_NATIVE_BUDGET 64"
detailed_route -output_drc $base/native/route_drc.rpt -drc_report_iter_step 1 -droute_end_iter 64 -or_seed 0 -verbose 1
puts "OVERNIGHT_NATIVE_FINAL_DRC [detailed_route_num_drvs]"
puts "OVERNIGHT_NATIVE_CONNECTIVITY [design_is_routed]"
write_db $base/native/final.tmp.odb
file rename $base/native/final.tmp.odb $base/native/final.odb
puts "OVERNIGHT_NATIVE_CHECKPOINT_SAVED"
