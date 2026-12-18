set top openframe_project_wrapper
set pd /OpenROAD-flow-scripts/flow/platforms/sky130hd
set ref /t/upstream/openframe_user_project
read_lef $pd/lef/sky130_fd_sc_hd.tlef
read_lef $pd/lef/sky130_fd_sc_hd_merged.lef
read_lef morphcore_soc.lef
read_lef $ref/lef/vccd1_connection.lef
read_lef $ref/lef/vssd1_connection.lef
read_def routed.def
set block [ord::get_db_block]
puts "DATABASE terms=[llength [$block getBTerms]] nets=[llength [$block getNets]] components=[llength [$block getInsts]]"
if {![design_is_routed -verbose]} {error "Incomplete signal routing"}
foreach iterm [[$block findInst u_resetbuf] getITerms] {
    puts "RESET [[$iterm getMTerm] getName] -> [[$iterm getNet] getName]"
}
write_def $top.def
write_db $top.odb
write_abstract_lef -bloat_occupied_layers $top.lef
write_verilog -include_pwr_gnd $top.v
define_process_corner -ext_model_index 0 X
set_extraction_rules_file $pd/rcx_patterns.rules
extract_parasitics -max_res 50 -coupling_threshold 0.1 -cc_model 10 -context_depth 5
write_spef $top.spef
