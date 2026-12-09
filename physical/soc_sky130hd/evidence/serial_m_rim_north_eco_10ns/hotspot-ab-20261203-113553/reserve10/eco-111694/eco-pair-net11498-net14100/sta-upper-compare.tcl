set platform /orfs-flow/flow/platforms/sky130hd
set sram /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
set case $::env(STA_CASE)
switch -- $case {
    before {set odb /checkpoint/drt_iter15.odb}
    upper {set odb /out/candidate-upper.odb}
    default {error "Unknown STA case $case"}
}
set out /out/sta-$case
file mkdir $out
cd $out
read_liberty $platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty $sram
read_db $odb
read_sdc /checkpoint/4_cts.sdc
set_propagated_clock [all_clocks]
puts "CLOCK_PERIOD [get_property [get_clocks core_clock] period]"
set target [get_nets net14100]
if {[llength $target] != 1} {error "Missing or ambiguous net14100"}
define_process_corner -ext_model_index 0 X
extract_parasitics -ext_model_file $platform/rcx_patterns.rules
write_spef $out/design.spef
read_spef $out/design.spef
report_parasitic_annotation
report_units
check_setup -verbose > $out/constraints.rpt
report_net net14100 -digits 7 > $out/target-net.rpt
report_worst_slack -max -digits 7
report_worst_slack -min -digits 7
report_tns -max -digits 7
report_tns -min -digits 7
foreach {kind delay check} {setup max max_delay hold min min_delay} {
    report_checks -path_delay $delay -sort_by_slack -group_path_count 5 -digits 7 > $out/worst-$kind.rpt
    report_checks -path_delay $delay -sort_by_slack -group_path_count 5 -format json > $out/worst-$kind.json
    report_checks -through $target -path_delay $delay -sort_by_slack -group_path_count 5 -format full_clock_expanded -fields {net input_pins slew capacitance} -digits 7 > $out/target-$kind.rpt
    report_checks -through $target -path_delay $delay -sort_by_slack -group_path_count 30 -format json > $out/target-$kind.json
    report_check_types -$check -violators -digits 7 > $out/violators-$kind.rpt
}
foreach {kind check} {slew max_slew cap max_capacitance} {
    report_check_types -$check -violators -digits 7 > $out/violators-$kind.rpt
    report_check_types -net $target -$check -max_count 40 -digits 7 > $out/target-$kind.rpt
}
puts "ROUTE_ECO_STA_COMPLETE $case"
