set f /orfs-flow/flow
read_liberty $f/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_db /result/6_final.odb
read_sdc /result/6_final.sdc
source $f/platforms/sky130hd/setRC.tcl
set_propagated_clock [all_clocks]
read_spef /result/6_final.spef
set b [ord::get_db_block]
puts "ELECTRICAL_BEFORE instances=[llength [$b getInsts]] connectivity=[design_is_routed]"
help repair_design
flush stdout
repair_design -slew_margin 10 -cap_margin 10 -verbose
detailed_placement -incremental -use_diamond_legalizer -max_displacement {25 30}
check_placement -verbose
puts "ELECTRICAL_EDIT_DONE instances=[llength [$b getInsts]] connectivity=[design_is_routed]"
write_db /pilot/electrical-edit-unverified.odb
