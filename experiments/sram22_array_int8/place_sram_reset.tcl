# Retain reset polarity while driving the SRAM's heavy rstb pin locally.
set block [ord::get_db_block]
set db [ord::get_db]
source [file join [file dirname [info script]] find_sram.tcl]
set macro [morphcore_sram_instance]
set pin [$macro findITerm rstb]
set source_net [$pin getNet]
set inverted_net [odb::dbNet_create $block sram_rstb_inverted]
set leaf_net [odb::dbNet_create $block sram_rstb_leaf]
set predriver [odb::dbInst_create $block [$db findMaster sky130_fd_sc_hd__clkinv_4] sram_rstb_inv1]
set driver [odb::dbInst_create $block [$db findMaster sky130_fd_sc_hd__clkinv_16] sram_rstb_inv2]
$pin disconnect
[$predriver findITerm A] connect $source_net
[$predriver findITerm Y] connect $inverted_net
[$driver findITerm A] connect $inverted_net
[$driver findITerm Y] connect $leaf_net
$pin connect $leaf_net
global_connect

# With R90, the rstb rectangle from LEF is near the right edge at yMin + 188.32 um.
# Pick nearby standard-cell rows on that side. Two site pitches keep clear of the row end.
set units [$block getDbUnitsPerMicron]
set macro_box [$macro getBBox]
set edge_x [$macro_box xMax]
set pin_y [expr {[$macro_box yMin] + round(188.32 * $units)}]
set slots [dict create]
foreach row [$block getRows] {
  set orient [$row getOrient]
  if {$orient ni {R0 MX}} { continue }
  set box [$row getBBox]
  set gap [expr {[$box xMin] - $edge_x}]
  set distance [expr {abs([$box yMin] - $pin_y)}]
  if {$gap < 0 || $gap > 8*$units || $distance > 12*$units} { continue }
  set x [expr {[$box xMin] + 2*[[$row getSite] getWidth]}]
  if {[$box xMax] - $x < 12*$units} { continue }
  if {![dict exists $slots $orient] || $distance < [lindex [dict get $slots $orient] 0]} {
    dict set slots $orient [list $distance [expr {double($x)/$units}] [expr {double([$box yMin])/$units}]]
  }
}
foreach {name orient} {sram_rstb_inv1 MX sram_rstb_inv2 R0} {
  if {![dict exists $slots $orient]} { error "No nearby SRAM reset buffer site ($orient)" }
  set location [lrange [dict get $slots $orient] 1 2]
  place_inst -name $name -location $location -orientation $orient -status FIRM
  puts "SRAM_RESET_BUFFER $name $location"
}
detailed_placement
check_placement -verbose
set_dont_touch [get_cells {sram_rstb_inv1 sram_rstb_inv2}]
set_dont_touch [get_nets {sram_rstb_inverted sram_rstb_leaf}]
