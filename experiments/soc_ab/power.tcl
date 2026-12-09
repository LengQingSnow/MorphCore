set platform /OpenROAD-flow-scripts/flow/platforms/sky130hd
set macro /project/experiments/sram22_1k_finish/macro/sram22_256x32m4w8
read_lef $platform/lef/sky130_fd_sc_hd.tlef
read_lef $platform/lef/sky130_fd_sc_hd_merged.lef
read_lef ${macro}.lef
read_liberty $platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty ${macro}_tt_025C_1v80.lib
read_verilog /input/mapped.v
link_design morphcore_soc
read_sdc /ab.sdc
report_worst_slack -max -digits 6
report_tns -max -digits 6
report_clock_min_period -clocks [get_clocks core_clock] -include_port_paths
report_checks -path_delay max -format summary -digits 6
report_power -digits 8
read_saif -scope mapped /input/mapped.saif
report_activity_annotation
report_power -digits 8
