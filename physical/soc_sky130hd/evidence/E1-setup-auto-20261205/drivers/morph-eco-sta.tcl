source /drivers/morph-eco-load.tcl
define_process_corner -ext_model_index 0 X
extract_parasitics -ext_model_file $platform/rcx_patterns.rules
set spef /tmp/morph-eco-verify-[pid].spef
write_spef $spef
read_spef $spef
file delete -- $spef
report_worst_slack -max -digits 6
report_worst_slack -min -digits 6
report_tns -max -digits 6
report_tns -min -digits 6
report_checks -path_delay max -group_path_count 8 -endpoint_path_count 1 -format full_clock_expanded -digits 4 > $out/setup-paths.rpt
puts "ECO_STA_DONE"
