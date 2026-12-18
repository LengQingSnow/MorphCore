set pd /OpenROAD-flow-scripts/flow/platforms/sky130hd
read_lef $pd/lef/sky130_fd_sc_hd.tlef
read_lef $pd/lef/sky130_fd_sc_hd_merged.lef
read_def antenna_joint.def
if {![design_is_routed -verbose]} {error "The input-only diagnostic has disconnected routing."}
check_antennas -verbose -report_file joint_antenna.rpt
