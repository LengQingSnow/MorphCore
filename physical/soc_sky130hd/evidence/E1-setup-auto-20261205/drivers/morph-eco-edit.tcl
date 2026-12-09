source /drivers/morph-eco-load.tcl

proc net_signatures {block} {
  set signatures {}
  set inst_shapes {}
  foreach i [$block getInsts] {
    dict set inst_shapes [$i getId] [list [[$i getMaster] getName] [$i getOrient] [$i getLocation]]
  }
  foreach n [$block getNets] {
    if {[$n getSigType] in {POWER GROUND}} {continue}
    set ends {}
    foreach t [$n getITerms] {
      set i [$t getInst]
      lappend ends [list [$i getName] [[$t getMTerm] getName] [dict get $inst_shapes [$i getId]]]
    }
    foreach t [$n getBTerms] {lappend ends [list port [$t getName]]}
    dict set signatures [$n getName] [lsort $ends]
  }
  return $signatures
}
set block [ord::get_db_block]
set before [net_signatures $block]
write_guides $out/original.guide
# Reopened ODB stores guides. The resizer also needs live FastRoute segments
# to refresh the timing of the networks it changes.
set_global_routing_layer_adjustment met1-met5 0.0
global_route -congestion_iterations 80 -congestion_report_file $out/pre-eco-congestion.rpt -verbose
estimate_parasitics -global_routing
define_process_corner -ext_model_index 0 X
extract_parasitics -ext_model_file $platform/rcx_patterns.rules
set spef /tmp/morph-eco-[pid].spef
write_spef $spef
read_spef $spef
file delete -- $spef
puts "ECO_SETUP_IN_MEMORY_STARTED"
flush stdout
set flags {-skip_last_gasp -skip_size_down -skip_vt_swap -skip_crit_vt_swap}
if {[info exists ::env(ECO_RESIZE_ONLY)] && $::env(ECO_RESIZE_ONLY) == 1} {
  lappend flags -sequence sizeup -skip_pin_swap -skip_buffering -skip_buffer_removal -skip_buffer_to_inverters -skip_gate_cloning
}
global_route -start_incremental
repair_timing -setup -max_iterations $::env(ECO_MAX_ITER) -max_passes 1 -max_repairs_per_pass 2 {*}$flags -verbose
puts "ECO_PRE_ROUTE_SETUP"
report_worst_slack -max -digits 6
report_tns -max -digits 6
global_connect
set_placement_padding -global -left 0 -right 0
detailed_placement -incremental -use_diamond_legalizer -max_displacement {25 30}
set ::env(FIX_ROW_POLARITY) 1
source /morphcore/physical/soc_sky130hd/align-row-power.tcl
check_placement -verbose
set ::env(FIX_ROW_POLARITY) 0
source /morphcore/physical/soc_sky130hd/align-row-power.tcl
if {$mismatches} {error "Power row polarity mismatch after ECO"}
global_route -end_incremental -congestion_report_file $out/post-eco-congestion.rpt
set after [net_signatures $block]
set dirty {}
dict for {name signature} $after {
  if {![dict exists $before $name] || [dict get $before $name] ne $signature} {
    lappend dirty $name
  }
}
set f [open $out/changed-nets.tcllist w]
puts $f [lsort $dirty]
close $f
puts "ECO_DIRTY_NETS [llength $dirty]"
if {![llength $dirty]} {puts "ECO_NO_GEOMETRY_CHANGES"; exit}
set live [open $out/live-net-names.txt w]
set reroute [open $out/reroute-net-names.txt w]
dict for {name signature} $after {
  puts $live $name
  if {[llength $signature] >= 2 && [lsearch -exact $dirty $name] >= 0} {puts $reroute $name}
}
close $live
close $reroute
write_guides $out/updated.guide
write_db $out/edited.odb
puts "ECO_EDITED_ODB_SAVED"
