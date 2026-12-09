set f /orfs-flow/flow
read_liberty $f/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_db /result/6_final.odb
read_sdc /result/6_final.sdc
source $f/platforms/sky130hd/setRC.tcl
set_propagated_clock [all_clocks]
set_routing_layers -signal met1-met5 -clock met3-met5
set_global_routing_layer_adjustment met1-met5 0.5
set block [ord::get_db_block]
puts "PILOT_BEFORE instances=[llength [$block getInsts]] connectivity=[design_is_routed]"
help repair_antennas
flush stdout
set status [repair_antennas -iterations 1]
puts "PILOT_REPAIR_RESULT $status"
puts "PILOT_AFTER instances=[llength [$block getInsts]] connectivity=[design_is_routed]"
write_db /pilot/antenna-edit-unverified.odb
puts "PILOT_NO_DRT_OUTPUT_COMPLETE"
