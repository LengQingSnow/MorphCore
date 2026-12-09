set platform /orfs-flow/flow/platforms/sky130hd
set results /work/results/sky130hd/sram22_probe/tt_10ns
read_liberty $platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /probe/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_db $results/6_final.odb
read_sdc $results/6_final.sdc
source $platform/setRC.tcl
read_spef $results/6_final.spef
set_propagated_clock [all_clocks]

set instance [[ord::get_db_block] findInst u_mem]
if {$instance eq "NULL"} {
  error "Missing u_mem"
}
set master [[$instance getMaster] getName]
if {$master ne "sram22_256x32m4w8" || [$instance getOrient] ne "R90"} {
  error "Unexpected SRAM master or orientation"
}
puts "SRAM_INSTANCE u_mem master=$master orient=[$instance getOrient]"
foreach {pin_name net_name} {vdd VDD vss VSS} {
  set net [[$instance findITerm $pin_name] getNet]
  if {$net eq "NULL" || [$net getName] ne $net_name} {
    error "SRAM $pin_name must connect to $net_name"
  }
  puts "SRAM_POWER $pin_name -> $net_name"
  check_power_grid -net $net_name -dont_require_terminals
}

set memory_inputs [get_pins {u_mem/addr* u_mem/din* u_mem/wmask* u_mem/ce u_mem/we}]
set memory_outputs [get_pins {u_mem/dout*}]
if {[llength $memory_inputs] != 46 || [llength $memory_outputs] != 32} {
  error "Unexpected SRAM signal pin counts"
}
foreach {label direction pins} [list into_sram -to $memory_inputs out_of_sram -through $memory_outputs] {
  foreach delay {max min} {
    puts "\n=== $label $delay ==="
    report_checks $direction $pins -path_delay $delay -format full_clock_expanded -fields {input_pins} -digits 4
  }
}
puts "\n=== Clock minimum period and pulse width ==="
report_check_types -min_period -min_pulse_width -digits 4
puts "\n=== Reset path and electrical limits ==="
report_checks -to [get_pins u_mem/rstb] -path_delay min_max -format full_clock_expanded -fields {input_pins slew cap} -digits 4
report_slews -digits 4 u_mem/rstb
report_check_types -max_slew -max_cap -violators -digits 4

puts "\n=== Global slack ==="
report_worst_slack -max -digits 4
report_worst_slack -min -digits 4
