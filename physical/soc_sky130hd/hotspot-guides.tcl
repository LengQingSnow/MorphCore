# A zero-reserve control and 20%-reserve candidate both start at the exact same
# post-resizer GRT placement, including clock/reset/data ECOs and corrected rows.
set fraction $::env(HOTSPOT_RESERVE)
if {$fraction ni {0.0 0.20}} {error "Select 0.0 (control) or 0.20 (candidate)"}
set flow /orfs-flow/flow
set e /out
read_liberty $flow/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_db /input/5_1_grt.odb
read_sdc /input/4_cts.sdc
source $flow/platforms/sky130hd/setRC.tcl
set_propagated_clock [all_clocks]
set b [ord::get_db_block]
set before [lsort [lmap i [$b getInsts] {list [$i getName] [[$i getMaster] getName] [$i getOrient] [$i getLocation]}]]
# Remove only old timing guides from this in-memory copy. Keep metal obstructions
# and PDN geometry intact. Stored inputs are mounted read-only.
set nguide 0
foreach net [$b getNets] {
  foreach g [$net getGuides] {odb::dbGuide_destroy $g; incr nguide}
}
if {!$nguide} {error "Expected nonempty canonical guide data"}
puts "OLD_GUIDES_REMOVED $nguide"
set_global_routing_layer_adjustment met1-met5 0.0
set_routing_layers -clock met3-met5
set_routing_layers -signal met1-met5
if {$fraction != 0} {
  foreach l {met1 met2} {
    set_global_routing_region_adjustment {1000 500 1200 700} -layer $l -adjustment $fraction
  }
}
global_route -congestion_iterations 120 -congestion_report_iter_step 20 -congestion_report_file $e/congestion.rpt -verbose
set after [lsort [lmap i [$b getInsts] {list [$i getName] [[$i getMaster] getName] [$i getOrient] [$i getLocation]}]]
if {$before ne $after} {error "The frozen placement or library cell choices changed"}
puts "FROZEN_INSTANCE_CHECK [llength $before] unchanged"
estimate_parasitics -global_routing
report_worst_slack -max -digits 6
report_worst_slack -min -digits 6
report_tns -max -digits 6
report_tns -min -digits 6
report_check_types -max_slew -max_capacitance -violators -digits 6 > $e/slew-cap.rpt
report_checks -path_delay max -digits 6 > $e/worst-setup.rpt
report_checks -path_delay min -digits 6 > $e/worst-hold.rpt
write_guides $e/route.guide
write_db $e/guides.odb
puts "HOTSPOT_GUIDE_TRIAL_FINISHED $fraction"
