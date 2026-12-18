set pd /OpenROAD-flow-scripts/flow/platforms/sky130hd
set ref /t/upstream/openframe_user_project
read_lef $pd/lef/sky130_fd_sc_hd.tlef
read_lef $pd/lef/sky130_fd_sc_hd_merged.lef
read_lef antenna_debug.lef
read_lef $ref/lef/vccd1_connection.lef
read_lef $ref/lef/vssd1_connection.lef
read_def openframe_project_wrapper.def
check_antennas -verbose -report_file projected_antenna.rpt
