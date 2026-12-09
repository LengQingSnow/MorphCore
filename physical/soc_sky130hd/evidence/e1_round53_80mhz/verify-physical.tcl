set p /morphcore/physical/soc_sky130hd
set f /orfs-flow/flow
set report /proof
read_liberty $f/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_db /result/6_final.odb
read_sdc /result/6_final.sdc
source $f/platforms/sky130hd/setRC.tcl
set_propagated_clock [all_clocks]
read_spef /result/6_final.spef
set b [ord::get_db_block]
report_clock_properties [all_clocks]
puts "SIGNAL_CONNECTIVITY [design_is_routed -verbose]"
proc check {tag script} {
  set code [catch {uplevel 1 $script} result]
  puts "FINAL_CHECK $tag code=$code result=$result"
  flush stdout
}
check PLACEMENT {check_placement -verbose}
set ::env(FIX_ROW_POLARITY) 0
source $p/align-row-power.tcl
puts "ROW_POLARITY_MISMATCHES $mismatches"
set n 0
set rails_bad 0
foreach inst [$b getInsts] {
  if {[[$inst getMaster] getName] ne "sram22_256x32m4w8"} {continue}
  incr n
  foreach {pin net} {vdd VDD vss VSS} {
    set iterm [$inst findITerm $pin]
    if {$iterm eq "NULL" || [$iterm getNet] eq "NULL" || [[$iterm getNet] getName] ne $net} {
      incr rails_bad
      puts "SRAM_RAIL_FAIL [$inst getName] $pin $net"
    } else {
      puts "SRAM_RAIL_OK [$inst getName] $pin $net"
    }
  }
}
puts "SRAM_RAIL_RESULT instances=$n bad=$rails_bad"
foreach net {VDD VSS} {
  check PDN_$net {check_power_grid -net $net -error_file $report/pdn-$net.rpt}
}
check CONSTRAINTS {check_setup -verbose > $report/check-setup.rpt}
check ELECTRICAL {report_check_types -max_slew -max_capacitance -violators -digits 6 > $report/slew-cap-violators.rpt}
check PARASITIC_ANNOTATION {report_parasitic_annotation -report_unannotated > $report/parasitic.rpt}
report_worst_slack -max -digits 6
report_worst_slack -min -digits 6
report_tns -max -digits 6
report_tns -min -digits 6
check ANTENNA {check_antennas -report_file $report/antenna.rpt}
puts "FINAL_AUDIT_RETURNED"
