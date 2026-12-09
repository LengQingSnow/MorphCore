set platform /orfs-flow/flow/platforms/sky130hd
read_liberty $platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_db $::env(TIMING_ODB)
read_sdc /baseline/clock.sdc
source $platform/setRC.tcl
set_propagated_clock [all_clocks]
report_clock_properties [all_clocks]
if {![design_is_routed]} {error "Clock analysis requires a connected routed snapshot"}
define_process_corner -ext_model_index 0 X
extract_parasitics -ext_model_file $platform/rcx_patterns.rules
set spef /tmp/morphcore-clock-[pid].spef
write_spef $spef
read_spef $spef
file delete $spef
if {[llength [info commands parasitics_source]]} {
  puts "PARASITICS_SOURCE [parasitics_source]"
}

foreach name {SRAM_CLK_LEAF_6_OUT14307 SRAM_CLK_LEAF_7_OUT14308} {
  set net [get_nets $name]
  set pins [get_pins -of_objects $net]
  if {[llength $pins] != 2} {error "Expected one clock buffer output and one SRAM clk on $name"}
  foreach pin $pins {
    set path [get_full_name $pin]
    puts "CLOCK_PIN_ARRIVAL $name $path"
    report_arrival -digits 6 $path
  }
  report_net $name
}
puts "CLOCK_SKEW_SETUP"
report_clock_skew -setup -digits 6
puts "CLOCK_SKEW_HOLD"
report_clock_skew -hold -digits 6
if {$::env(FULL_STA) eq "1"} {
  report_worst_slack -max -digits 6
  report_tns -max -digits 6
  report_worst_slack -min -digits 6
  report_tns -min -digits 6
}
puts "CLOCK_STA_DONE"
