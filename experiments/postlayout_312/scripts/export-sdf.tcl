read_liberty /sky130/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /sram/sram22_256x32m4w8_tt_025C_1v80.lib
read_db /out/6_final.odb
read_sdc /out/6_final.sdc
read_spef /out/6_final.spef
report_worst_slack -max -digits 6
report_worst_slack -min -digits 6
write_sdf -include_typ -digits 5 -no_timestamp /out/6_final.tt.sdf
