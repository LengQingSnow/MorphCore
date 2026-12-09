set out /closure
set soc /morphcore/physical/soc_sky130hd
set f /orfs-flow/flow/platforms/sky130hd
set macro /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8
read_liberty $f/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty ${macro}_tt_025C_1v80.lib
read_db $soc/evidence/e1_round53_80mhz/closure-pdn-final/soc-pdn.odb
read_sdc $out/clock.sdc
source $f/setRC.tcl
set_propagated_clock [all_clocks]
if {![design_is_routed]} {error "Expected connected routed PDN baseline"}
read_spef $soc/artifacts/results/sky130hd/morphcore_soc/e1_round53_80mhz/6_final.spef
set b [ord::get_db_block]
foreach {power ground} {VPWR VGND VPB VNB vdd vss} {
  add_global_connection -net VDD -pin_pattern "^$power\$" -power
  add_global_connection -net VSS -pin_pattern "^$ground\$" -ground
}
repair_design -slew_margin 10 -cap_margin 10 -verbose
detailed_placement -incremental -use_diamond_legalizer -max_displacement {25 30}
set ::env(FIX_ROW_POLARITY) 1
source $soc/align-row-power.tcl
global_connect
check_placement -verbose

set old_wires 0
set clock_names [dict create]
foreach net [$b getNets] {
  if {[$net isSpecial]} {continue}
  if {[$net getSigType] eq "CLOCK"} {
    dict set clock_names [$net getName] 1
  }
  set wire [$net getWire]
  if {$wire ne "NULL"} {
    odb::dbWire_destroy $wire
    incr old_wires
  }
}
set_routing_layers -signal met1-met5 -clock met3-met5
set_global_routing_layer_adjustment met1-met5 0.0
proc summarize_antenna {stage path clock_names} {
  set f [open $path r]
  set net ""
  set violated [dict create]
  while {[gets $f line] >= 0} {
    if {[regexp {^Net:\s+(.+)$} $line -> name]} {
      set net [string trim $name]
    } elseif {$net ne "" && [string first "(VIOLATED)" $line] >= 0} {
      dict set violated $net 1
    }
  }
  close $f
  set clock_remaining {}
  foreach name [dict keys $violated] {
    if {[dict exists $clock_names $name]} {lappend clock_remaining $name}
  }
  set pilot_remaining {}
  foreach name {_001424_ _001612_ _000399_ _000690_} {
    if {[dict exists $violated $name]} {lappend pilot_remaining $name}
  }
  puts "ANTENNA_ESTIMATE stage=$stage nets=[dict size $violated] pilot_remaining=$pilot_remaining clock_remaining=$clock_remaining"
}
puts "CLOSURE_GLOBAL_ROUTE_START cleared_detailed_signal_wires=$old_wires"
flush stdout
global_route -congestion_iterations 120 -congestion_report_file $out/congestion-before-antenna.rpt -verbose
write_guides $out/before-antenna.guide
write_db $out/before-antenna.odb
check_antennas -report_file $out/antenna-before.rpt
summarize_antenna before $out/antenna-before.rpt $clock_names
repair_antennas -jumper_only -iterations 1
write_guides $out/after-jumper.guide
write_db $out/after-jumper.odb
check_antennas -report_file $out/antenna-after-jumper.rpt
summarize_antenna after_jumper $out/antenna-after-jumper.rpt $clock_names

set known_inst [dict create]
foreach inst [$b getInsts] {
  dict set known_inst [$inst getName] 1
}
repair_antennas -diode_only -iterations 1
set diode_clk {}
set diodes 0
foreach inst [$b getInsts] {
  if {[dict exists $known_inst [$inst getName]]} {continue}
  incr diodes
  foreach pin [$inst getITerms] {
    set net [$pin getNet]
    if {$net ne "NULL" && [dict exists $clock_names [$net getName]]} {
      lappend diode_clk $inst
      puts "CLOCK_DIODE_DEFERRED [$inst getName] [$net getName]"
      break
    }
  }
}
global_route -start_incremental
foreach diode $diode_clk {odb::dbInst_destroy $diode}
set ::env(FIX_ROW_POLARITY) 1
source $soc/align-row-power.tcl
global_connect
check_placement -verbose
global_route -end_incremental -congestion_report_file $out/congestion-after-antenna.rpt
write_guides $out/final.guide

set guided 0
set missing {}
foreach net [$b getNets] {
  if {[$net isSpecial] || [$net getSigType] in {POWER GROUND}} {continue}
  if {[llength [$net getGuides]]} {
    incr guided
  } elseif {[llength [$net getITerms]] + [llength [$net getBTerms]] > 1} {
    lappend missing [$net getName]
  }
}
puts "GUIDE_COVERAGE guided=$guided unguided_multi_terminal=[llength $missing] sample=[lrange $missing 0 19]"
if {$guided < 65000} {error "Incomplete guide map: only $guided guided nets"}
set missing_file [open $out/unguided-nets.txt w]
foreach name $missing {puts $missing_file $name}
close $missing_file
check_antennas -report_file $out/antenna-after-diodes.rpt
summarize_antenna after_diodes $out/antenna-after-diodes.rpt $clock_names
estimate_parasitics -global_routing
report_worst_slack -max -digits 6
report_worst_slack -min -digits 6
report_tns -max -digits 6
report_tns -min -digits 6
report_check_types -max_slew -max_capacitance -violators > $out/pre-drt-electrical.rpt
puts "CLOSURE_CANDIDATE_READY guided=$guided ordinary_diodes=[expr {$diodes-[llength $diode_clk]}] deferred_clock_diodes=[llength $diode_clk]"
write_db $out/detailed-input.tmp.odb
file rename $out/detailed-input.tmp.odb $out/detailed-input.odb
source /drivers/route-native.tcl
