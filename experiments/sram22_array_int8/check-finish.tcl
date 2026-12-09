set platform /orfs-flow/flow/platforms/sky130hd
set design morphcore_sram_int8_k2
if {[info exists ::env(MORPHCORE_DESIGN_NAME)] && $::env(MORPHCORE_DESIGN_NAME) ne ""} {
  set design $::env(MORPHCORE_DESIGN_NAME)
}
set results /work/results/sky130hd/$design/tt_10ns
read_liberty $platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_db $results/6_final.odb
read_sdc $results/6_final.sdc
source $platform/setRC.tcl
read_spef $results/6_final.spef
set_propagated_clock [all_clocks]
source [file join [file dirname [info script]] find_sram.tcl]
set macro [morphcore_sram_instance]
set macro_name [$macro getName]
if {$macro eq "NULL" || [[$macro getMaster] getName] ne "sram22_256x32m4w8" ||
    [$macro getOrient] ne "R90"} {
  error "Missing or incorrect SRAM hard macro"
}
puts "SRAM_INSTANCE [$macro getName] [[$macro getMaster] getName] [$macro getOrient]"
foreach {pin_name net_name} {vdd VDD vss VSS} {
  set net [[$macro findITerm $pin_name] getNet]
  if {$net eq "NULL" || [$net getName] ne $net_name} {
    error "SRAM pin $pin_name is not on $net_name"
  }
  check_power_grid -net $net_name -dont_require_terminals
}

set dout [get_pins $macro_name/dout*]
if {[llength $dout] != 32} { error "Unexpected SRAM output pin count" }
foreach sense {max min} {
  puts "\n=== System worst $sense ==="
  report_checks -path_delay $sense -fields {input_pins} -digits 4
  puts "\n=== SRAM read $sense ==="
  report_checks -through $dout -path_delay $sense -fields {input_pins} -digits 4
  puts "\n=== SRAM reset $sense ==="
  report_checks -to [get_pins $macro_name/rstb] -path_delay $sense -fields {input_pins} -digits 4
}
report_slews -digits 4 $macro_name/rstb
report_check_types -max_slew -min_period -violators -digits 4
report_worst_slack -max -digits 4
report_worst_slack -min -digits 4
report_tns -max -digits 4
report_tns -min -digits 4
check_antennas
