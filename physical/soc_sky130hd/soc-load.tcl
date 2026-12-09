# Preserve the pinned ORFS flow. Use the alternate legalizer when CTS or
# routing inserts cells in the narrow channels between the SRAM macros.
source /upstream/load.tcl
if {![llength [info commands ::morphcore_detailed_placement]]} {
  rename ::detailed_placement ::morphcore_detailed_placement
  proc ::detailed_placement {args} {
    if {[lsearch -exact $args -use_diamond_legalizer] < 0} {
      lappend args -use_diamond_legalizer
      if {[lsearch -exact $args -incremental] < 0} {lappend args -incremental}
      if {[lsearch -exact $args -max_displacement] < 0} {lappend args -max_displacement {500 550}}
    }
    ::morphcore_detailed_placement {*}$args
  }
}

# Cluster-size 1 in this CTS executable discarded all 14 root sinks. Retain
# its verified default topology, then isolate each macro clock with a real cell.
if {$::env(FLOW_VARIANT) in {serial_m_rim_north_10ns serial_m_rim_north_eco_10ns} && ![llength [info commands ::morphcore_clock_tree_synthesis]]} {
  rename ::clock_tree_synthesis ::morphcore_clock_tree_synthesis
  proc ::clock_tree_synthesis {args} {
    ::morphcore_clock_tree_synthesis {*}$args
    source /morphcore/physical/soc_sky130hd/buffer-macro-clocks.tcl
  }
}
if {$::env(FLOW_VARIANT) eq "serial_m_rim_north_eco_10ns" && [llength [info commands ::global_route_helper]] && ![llength [info commands ::morphcore_recover_power]]} {
  rename ::recover_power ::morphcore_recover_power
  proc ::recover_power {} {
    ::morphcore_recover_power
    source /morphcore/physical/soc_sky130hd/finish-macro-slew.tcl
  }
}
# Antenna repair runs after detailed_route and before ORFS saves its normal
# checkpoint. Keep the raw completed route if a later repair or check fails.
if {$::env(FLOW_VARIANT) eq "serial_m_rim_north_eco_10ns" && ![llength [info commands ::morphcore_detailed_route]]} {
  rename ::detailed_route ::morphcore_detailed_route
  proc ::detailed_route {args} {
    ::morphcore_detailed_route {*}$args
    set raw $::env(RESULTS_DIR)/5_detail_before_antenna.odb
    if {![file exists $raw]} {
      write_db $raw
      puts "SOC_RAW_DETAILED_ROUTE_CHECKPOINT $raw"
    }
  }
}
