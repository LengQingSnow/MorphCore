# Read the routed design and the matching post-route extraction before analyzing it.
set p $::env(PHYSICAL_HOME)
set f $::env(FLOW_HOME)
set r $::env(PHYSICAL_RESULTS)
set report $::env(PHYSICAL_EVIDENCE)
read_liberty $f/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_db $r/6_final.odb
read_sdc $r/6_final.sdc
set_propagated_clock [all_clocks]
read_spef $r/6_final.spef
set block [ord::get_db_block]
if {[$block getName] ne {morphcore_soc}} {error "Incorrect ODB [$block getName]"}
set route_complete [design_is_routed -verbose]
puts "ALL_SIGNALS_ROUTED $route_complete"
check_placement -verbose
set ::env(FIX_ROW_POLARITY) 0
source $p/align-row-power.tcl
set final_row_errors $mismatches
set n 0
foreach inst [$block getInsts] {
  if {[[$inst getMaster] getName] ne {sram22_256x32m4w8}} {continue}
  incr n
  foreach pair {{vdd VDD} {vss VSS}} {
    lassign $pair pin reference_net
    set iterm [$inst findITerm $pin]
    if {$iterm eq "NULL" || [$iterm getNet] eq "NULL" || [[$iterm getNet] getName] ne $reference_net} {
      error "Missing connection [$inst getName]/$pin to $reference_net"
    }
  }
  puts "MACRO_RAILS_OK [$inst getName] vdd=VDD vss=VSS"
}
if {$n != 13} {error "Expected 13 SRAMs; saw $n"}
# This checks physical PDN connectivity in addition to the instance pin names.
foreach rail {VDD VSS} {
  check_power_grid -net $rail -error_file $report/pdn-$rail.rpt
}
check_setup -verbose > $report/check-setup.rpt
report_checks -unconstrained -path_delay max -group_path_count 20 > $report/unconstrained.rpt
report_check_types -max_slew -max_capacitance -violators -digits 6 > $report/slew-cap-violators.rpt
report_checks -path_delay max -format full_clock_expanded -digits 6 > $report/worst-setup.rpt
report_checks -path_delay min -format full_clock_expanded -digits 6 > $report/worst-hold.rpt
report_worst_slack -max -digits 6
report_worst_slack -min -digits 6
report_tns -max -digits 6
report_tns -min -digits 6
report_power -digits 6 > $report/power.rpt
report_activity_annotation > $report/activity.rpt
report_parasitic_annotation -report_unannotated > $report/parasitic.rpt
set antennas [check_antennas -report_file $report/antenna.rpt]
puts "FINAL_ANTENNA_RETURN $antennas"
if {!$route_complete || $final_row_errors || $antennas} {error "Final physical audit failed; inspect signal routing, row polarity and antenna reports"}
puts "CHECK_FINAL_FINISHED"
