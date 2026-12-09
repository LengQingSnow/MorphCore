set f /orfs-flow/flow/platforms/sky130hd
set p /morphcore/physical/soc_sky130hd
set result /baseline
read_liberty $f/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_db /input/soc-pdn.odb
read_sdc $result/6_final.sdc
source $f/setRC.tcl
set_propagated_clock [all_clocks]
if {![design_is_routed]} {error "Expected routed input for signal ECO"}
read_spef $result/6_final.spef
set b [ord::get_db_block]
set pins_before [dict create]
foreach i [$b getInsts] {
  dict set pins_before [$i getName] [list [$i getLocation] [$i getOrient] [[$i getMaster] getName]]
}
foreach {power ground} {VPWR VGND VPB VNB vdd vss} {
  add_global_connection -net VDD -pin_pattern "^$power\$" -power
  add_global_connection -net VSS -pin_pattern "^$ground\$" -ground
}
puts "SIGNAL_PREP_INPUT instances=[llength [$b getInsts]]"
repair_design -slew_margin 10 -cap_margin 10 -verbose
detailed_placement -incremental -use_diamond_legalizer -max_displacement {25 30}
set ::env(FIX_ROW_POLARITY) 1
source $p/align-row-power.tcl
global_connect
check_placement -verbose
write_db /closure/pre-grt.odb
set_routing_layers -signal met1-met5 -clock met3-met5
set_global_routing_layer_adjustment met1-met5 0.0
global_route -congestion_iterations 120 -congestion_report_file /closure/congestion-before-ant.rpt -verbose
write_guides /closure/pre-antenna.guide
write_db /closure/pre-antenna.odb
puts "SIGNAL_PREP_GRT_SAVED"
flush stdout
repair_antennas -iterations 3 -ratio_margin 5
set ::env(FIX_ROW_POLARITY) 1
source $p/align-row-power.tcl
global_connect
check_placement -verbose
set dirty [dict create]
foreach i [$b getInsts] {
  set new [list [$i getLocation] [$i getOrient] [[$i getMaster] getName]]
  if {[dict exists $pins_before [$i getName]] && [dict get $pins_before [$i getName]] eq $new} {continue}
  foreach pin [$i getITerms] {
    set n [$pin getNet]
    if {$n eq "NULL" || [$n isSpecial]} {continue}
    dict set dirty [$n getName] 1
  }
}
foreach n [$b getNets] {
  if {![$n isSpecial] && [$n getWire] eq "NULL" && [llength [$n getITerms]] + [llength [$n getBTerms]] > 1} {
    dict set dirty [$n getName] 1
  }
}
set fd [open /closure/dirty-nets.txt w]
foreach n [lsort [dict keys $dirty]] {puts $fd $n}
close $fd
write_guides /closure/antenna.guide
write_db /closure/pre-drt.odb
puts "SIGNAL_PREP_CHECKPOINT_SAVED dirty_nets=[dict size $dirty]"
