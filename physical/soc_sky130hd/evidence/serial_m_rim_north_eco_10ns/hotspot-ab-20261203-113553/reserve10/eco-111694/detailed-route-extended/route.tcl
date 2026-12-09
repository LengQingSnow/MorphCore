set parent /morphcore/physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/hotspot-ab-20261203-113553/reserve10/eco-111694/route-live2
set flow /orfs-flow/flow
read_liberty $flow/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_db $parent/guides.odb
read_sdc /input/4_cts.sdc
source $flow/platforms/sky130hd/setRC.tcl
set_propagated_clock [all_clocks]
set_routing_layers -signal met1-met5 -clock met3-met5
set b [ord::get_db_block]
if {[llength [$b getInsts]] != 90037} {error "Wrong instance count"}
set n [$b findNet _055288_]
if {[$n getName] ne "_055288_" || ![llength [$n getGuides]]} {error "Missing updated net guides"}
foreach {inst master} {_101881_ nor2_2 _084954_ nor2_4 _111694_ a21oi_2} {
    if {[[[$b findInst $inst] getMaster] getName] ne "sky130_fd_sc_hd__${master}"} {error "Unexpected cell $inst"}
}
puts "CANDIDATE_ODB_LOADED"
set_debug_level DRT snapshot 1
file mkdir /out/snapshots
if {[catch {detailed_route_debug -snapshot_dir /out/snapshots} msg]} {puts "SNAPSHOT_DIR_DEFAULT $msg"}
detailed_route -output_drc /out/route_drc.rpt -output_maze /out/maze.log -save_guide_updates -verbose 1 -drc_report_iter_step 1 -droute_end_iter 64
puts "ROUTE_FINAL_DRVS [detailed_route_num_drvs]"
write_db /out/trial-detail.odb
puts "TRIAL_DATABASE_WRITTEN"
