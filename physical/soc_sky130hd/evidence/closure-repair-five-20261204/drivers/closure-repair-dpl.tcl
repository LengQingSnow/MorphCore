# Use ORFS's normal upstream input unless its last placement actually left overlaps.
# The failed checkpoint keeps negotiated positions; diamond search relocates overlaps.
utl::set_metrics_stage "detailedplace__{}"
source $::env(SCRIPTS_DIR)/load.tcl
set failed $::env(RESULTS_DIR)/3_5_place_dp-failed.odb
set previous $::env(RESULTS_DIR)/3_4_place_resized.odb
set recover [expr {[file exists $failed] && [file mtime $failed] >= [file mtime $previous]}]
if {$recover} {
  load_design 3_5_place_dp-failed.odb 2_floorplan.sdc
} else {
  load_design 3_4_place_resized.odb 2_floorplan.sdc
}
# The north-only floorplan keeps logic in the center during global
# placement. Mark those same regions soft before final legalization so
# fixed well taps in exterior rows can remain at their legal sites.
if {[string match {*_rim_north_*} $::env(FLOW_VARIANT)]} {
  set block [ord::get_db_block]; set softened 0
  foreach blockage [$block getBlockages] {
    set box [$blockage getBBox]
    if {[$box yMin] >= 1455000} {
      $blockage setSoft
      incr softened
    }
  }
  set expected 7
  if {[info exists ::env(CLOSURE_NORTH_GAPS_REMOVED)]} {set expected 1}
  if {$softened != $expected} {error "Expected $expected north placement reservations, got $softened"}
}
source $::env(PLATFORM_DIR)/setRC.tcl
set_placement_padding -global -left $::env(CELL_PAD_IN_SITES_DETAIL_PLACEMENT) -right $::env(CELL_PAD_IN_SITES_DETAIL_PLACEMENT)
if {$recover} {
  detailed_placement -incremental -use_diamond_legalizer -max_displacement {500 550}
} else {
  detailed_placement -use_diamond_legalizer -max_displacement {500 550}
}
if {$::env(ENABLE_DPO)} { improve_placement }
optimize_mirroring
utl::info FLW 12 "Placement violations [check_placement -verbose]."
estimate_parasitics -placement
report_metrics 3 "detailed place" true false
write_db $::env(RESULTS_DIR)/3_5_place_dp.odb
