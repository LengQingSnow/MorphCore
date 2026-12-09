# Add li1 metal at the six reported L1M1 access points of the ping-pong layout.
set_thread_count 4
read_db /eco/candidate.odb
set block [ord::get_db_block]

proc li1_via_junction {wire x y} {
  set decoder [odb::new_dbWireDecoder]
  $decoder begin $wire
  set junction -1
  set point_x {}
  set point_y {}
  set point_junction -1
  set point_layer {}
  while {1} {
    set code [$decoder next]
    if {$code == $::odb::dbWireDecoder_END_DECODE} { break }
    if {$code == $::odb::dbWireDecoder_POINT || $code == $::odb::dbWireDecoder_POINT_EXT} {
      lassign [$decoder getPoint] point_x point_y
      set point_junction [$decoder getJunctionId]
      set point_layer [[$decoder getLayer] getName]
    }
    if {$code != $::odb::dbWireDecoder_TECH_VIA || $point_x ne $x || $point_y ne $y ||
        [[$decoder getTechVia] getName] ne "L1M1_PR_MR"} { continue }
    if {[[$decoder getLayer] getName] eq "li1"} {
      set junction [$decoder getJunctionId]
    } elseif {$point_layer eq "li1"} {
      set junction $point_junction
    }
    if {$junction >= 0} { break }
  }
  odb::delete_dbWireDecoder $decoder
  if {$junction < 0} { error "No matching li1 via at ($x,$y)" }
  return $junction
}

foreach {name x} {
  clknet_leaf_291_clk_regs 554990
  _12722_ 687470
  _11265_ 699890
  _11313_ 830070
  clknet_leaf_238_clk_regs 856750
  _12575_ 963930
} {
  set y 237830
  set net [$block findNet $name]
  set wire [$net getWire]
  set junction [li1_via_junction $wire $x $y]
  set encoder [odb::new_dbWireEncoder]
  $encoder append $wire
  $encoder newPath $junction
  # The NAND pins in this row have other li1 nets just above the access point.
  set top [expr {[string match {clknet_*} $name] ? 200 : 85}]
  $encoder addRect -115 -85 115 $top
  $encoder end
  odb::delete_dbWireEncoder $encoder
  puts "PINGPONG_LI1_ECO $name $x $y junction=$junction"
}

if {![design_is_routed -verbose]} { error "Unrouted signal" }
write_db /trial/candidate.odb
write_def /trial/candidate.def
set failed [check_antennas -report_file /trial/antenna.rpt]
drt::check_drc -box {554000 236000 965000 239000} -output_file /trial/local-drc.rpt
if {$failed || [file size /trial/local-drc.rpt] != 0} {
  error "Antenna or local DRC violations remain"
}
