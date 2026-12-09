# Repair the four routed antenna violations and the li1 DRC marker for the GEMM baseline.
set_thread_count 4
read_db /trial/base/5_2_route.odb
set block [ord::get_db_block]
set db [ord::get_db]
set macro [$block findInst u_npu.u_npu.u_sram.u_mem]
set diode_master [$db findMaster sky130_fd_sc_hd__diode_2]
set via [[$db getTech] findVia L1M1_PR_MR]
if {[$block getDbUnitsPerMicron] != 1000 || [$macro getOrient] ne "R90" ||
    [$macro getLocation] ne "100000 200000" || $diode_master eq "NULL" || $via eq "NULL"} {
  error "Unexpected SRAM position, scale, or technology"
}

proc routed_point {wire layer x y} {
  set decoder [odb::new_dbWireDecoder]
  $decoder begin $wire
  set junction -1
  while {1} {
    set code [$decoder next]
    if {$code == $::odb::dbWireDecoder_END_DECODE} { break }
    if {$code ni [list $::odb::dbWireDecoder_POINT $::odb::dbWireDecoder_POINT_EXT $::odb::dbWireDecoder_TECH_VIA]} { continue }
    if {[[$decoder getLayer] getName] ne $layer || [$decoder getPoint] ne "$x $y"} { continue }
    set junction [$decoder getJunctionId]
    break
  }
  odb::delete_dbWireDecoder $decoder
  if {$junction < 0} { error "No $layer route at ($x,$y)" }
  return $junction
}

# Keep the existing route to each signal pin and branch to a nearby diode on met1.
set reference [$block findInst ANTENNA_100]
foreach {sink pin_name expected_net x y orientation junction_x wire_y via_x} {
  u_npu.u_npu.u_sram.u_mem {addr[2]} net726 393760 359040 R0   392150 360230 394220
  u_npu.u_npu.u_sram.u_mem {addr[1]} net727 393760 364480 R0   392150 366690 394220
  u_npu.u_npu.u_sram.u_mem {addr[0]} net1329 393760 372640 MX  392150 373490 394220
  _24499_ A {} 426420 334560 MX                              425270 335410 426880
} {
  set net [[[$block findInst $sink] findITerm $pin_name] getNet]
  set net_name [$net getName]
  if {$expected_net eq ""} {
    set expected_net {u_npu.u_npu.u_core.u_array.g_cell\[0\].u_mac.extended_product\[14\]}
  }
  if {$net_name ne $expected_net || [llength [$net getBTerms]] != 0} {
    error "Unexpected net at $sink/$pin_name: $net_name"
  }
  set wire [$net getWire]
  set junction [routed_point $wire met1 $junction_x $wire_y]
  set name gemm_eco_diode_[string map {{[} {} {]} {} {_} {}} $pin_name]_$x
  set diode [odb::dbInst_create $block $diode_master $name]
  place_inst -name $name -location [list [expr {$x/1000.0}] [expr {$y/1000.0}]] \
    -orientation $orientation -status FIRM
  if {[$diode getLocation] ne "$x $y"} { error "Unexpected diode placement for $name" }
  foreach term [$reference getITerms] {
    set terminal_name [[$term getMTerm] getName]
    set connection [$term getNet]
    if {$terminal_name ne "DIODE" && $connection ne "NULL"} {
      [$diode findITerm $terminal_name] connect $connection
    }
  }
  set diode_pin [$diode findITerm DIODE]
  $diode_pin connect $net
  set encoder [odb::new_dbWireEncoder]
  $encoder append $wire
  $encoder newPath $junction
  $encoder addPoint $via_x $wire_y
  $encoder addTechVia $via
  $encoder addITerm $diode_pin
  $encoder end
  odb::delete_dbWireEncoder $encoder
  puts "GEMM_ANTENNA_ECO $net_name $name via=$via_x,$wire_y"
}

# Match the combined li1 width at the offending via on _10486_.
set wire [[$block findNet _10486_] getWire]
set junction [routed_point $wire li1 584430 237830]
set encoder [odb::new_dbWireEncoder]
$encoder append $wire
$encoder newPath $junction
$encoder addRect -115 -85 115 85
$encoder end
odb::delete_dbWireEncoder $encoder
puts "GEMM_LI1_ECO _10486_ 584430 237830"

check_placement -verbose
if {![design_is_routed -verbose]} { error "Unrouted signal" }
write_db /trial/eco/candidate.odb
write_def /trial/eco/candidate.def
set failed [check_antennas -report_file /trial/eco/antenna.rpt]
drt::check_drc -output_file /trial/eco/local-drc.rpt
if {$failed || [file size /trial/eco/local-drc.rpt] != 0} {
  error "Antenna or geometry violations remain"
}
puts GEMM_PHYSICAL_ECO_PASSED
