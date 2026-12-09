source /drivers/postroute-load.tcl
if {![design_is_routed]} {error "Round 46 does not have a complete route"}
set prefix $::env(CLOSURE_PREFIX)
closure_stage ${prefix}_baseline
closure_antennas $prefix-before

# The native allocator starts at the first free index, then counts upward.
# Fill gaps using only existing high-index diodes so new indices are all free.
set indexed {}
foreach inst [$block getInsts] {
  if {![regexp {^ANTENNA_([1-9][0-9]*)$} [$inst getName] -> id]} {continue}
  if {[[$inst getMaster] getType] ne "CORE_ANTENNACELL"} {
    error "Unexpected native antenna instance master for [$inst getName]"
  }
  dict set indexed $id $inst
}
set existing [dict size $indexed]
set donors [lsort -integer -decreasing [dict keys $indexed]]
set renamed 0
set map [open /closure/renamed-diodes.tsv w]
puts $map "before\tafter\tlocation_dbu"
for {set id 1} {$id <= $existing} {incr id} {
  if {[dict exists $indexed $id]} {continue}
  set donor [lindex $donors $renamed]
  if {$donor <= $existing} {error "No high-index diode available for index $id"}
  set inst [dict get $indexed $donor]
  set old [$inst getName]
  set new ANTENNA_$id
  set location [$inst getLocation]
  if {![$inst rename $new] || [$inst getName] ne $new || [$inst getLocation] ne $location} {
    error "Failed to rename $old to $new"
  }
  puts $map "$old\t$new\t$location"
  incr renamed
}
close $map
puts "ROUND46_ANTENNA_NAMES existing=$existing renamed=$renamed next=[expr {$existing + 1}]"

set placements {}
foreach inst [$block getInsts] {
  dict set placements [$inst getName] [list [$inst getLocation] [$inst getOrient]]
}
set_global_routing_layer_adjustment met1-met5 0.5
closure_stage ${prefix}_diode_repair
set native_result [repair_antennas sky130_fd_sc_hd__diode_2 -diode_only -iterations 1]
set new_diodes 0
set moved 0
set affected {}
foreach inst [$block getInsts] {
  set name [$inst getName]
  if {[dict exists $placements $name]} {
    if {[dict get $placements $name] eq [list [$inst getLocation] [$inst getOrient]]} {continue}
    incr moved
  } elseif {[[$inst getMaster] getType] eq "CORE_ANTENNACELL"} {
    incr new_diodes
  }
  foreach pin [$inst getITerms] {
    set net [$pin getNet]
    if {$net ne "NULL" && ![$net isSpecial]} {dict set affected [$net getName] 1}
  }
}
puts "ROUND46_ANTENNA_RESULT native_return=$native_result new_diodes=$new_diodes moved=$moved affected_nets=[dict size $affected] routed=[design_is_routed]"
foreach {power ground} {VPWR VGND VPB VNB vdd vss} {
  add_global_connection -net VDD -pin_pattern "^$power\$" -power
  add_global_connection -net VSS -pin_pattern "^$ground\$" -ground
}
global_connect
closure_save $prefix-after-native
write_guides /closure/$prefix-after-native.guide
closure_stage ${prefix}_saved
closure_antennas $prefix-immediate
closure_stage ${prefix}_measured
