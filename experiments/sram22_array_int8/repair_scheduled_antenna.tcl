# Local antenna and li1 geometry ECO for the scheduled NPU.
set_thread_count 4
set e /morphcore/experiments/sram22_array_int8
set run sky130hd/morphcore_npu_scheduled/tt_10ns
read_db $e/artifacts_scheduled/results/$run/5_2_route.odb
source $e/find_sram.tcl
set macro [morphcore_sram_instance]
set db [ord::get_db]
set block [ord::get_db_block]
set tech [$db getTech]
set diode_master [$db findMaster sky130_fd_sc_hd__diode_2]
set via [$tech findVia L1M1_PR_MR]
if {[$block getDbUnitsPerMicron] != 1000 || [$macro getOrient] ne "R90" ||
    [$macro getLocation] ne "100000 200000" || $diode_master eq "NULL" || $via eq "NULL"} {
  error "Unexpected macro location, scale, or SKY130HD library"
}

proc met1_junction {wire x y} {
  set decoder [odb::new_dbWireDecoder]
  $decoder begin $wire
  set junction -1
  while {1} {
    set code [$decoder next]
    if {$code == $::odb::dbWireDecoder_END_DECODE} { break }
    if {$code != $::odb::dbWireDecoder_POINT && $code != $::odb::dbWireDecoder_POINT_EXT} { continue }
    if {[[$decoder getLayer] getName] ne "met1"} { continue }
    lassign [$decoder getPoint] point_x point_y
    if {$point_x == $x && $point_y == $y} {
      set junction [$decoder getJunctionId]
      break
    }
  }
  odb::delete_dbWireDecoder $decoder
  if {$junction < 0} { error "No existing met1 junction at ($x,$y)" }
  return $junction
}

# Per row: SRAM input bit, routed net, diode origin in DBU, cell orientation,
# the existing met1 junction, and the x-cooraddrate of the new via.
foreach {bit net_name cell_x cell_y orientation junction_x y via_x} {
  1 net716 396060 364480 R0 396750 366350 396750
} {
  set macro_pin [$macro findITerm [format {addr[%d]} $bit]]
  set net [$macro_pin getNet]
  if {[$net getName] ne $net_name || [llength [$net getBTerms]] != 0} {
    error "Unexpected connectivity at SRAM addr\[$bit\]"
  }
  set reference {}
  foreach pin [$net getITerms] {
    set inst [$pin getInst]
    if {[$inst getMaster] eq $diode_master} {
      set reference $inst
      break
    }
  }
  if {$reference eq ""} { error "Existing diode not found on $net_name" }
  set wire [$net getWire]
  set junction [met1_junction $wire $junction_x $y]
  set name eco_sram_addr_${bit}_diode
  set diode [odb::dbInst_create $block $diode_master $name]
  place_inst -name $name -location [list [expr {$cell_x/1000.0}] [expr {$cell_y/1000.0}]] \
    -orientation $orientation -status FIRM
  if {[$diode getLocation] ne "$cell_x $cell_y"} { error "Unexpected diode placement" }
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
  if {$via_x != $junction_x} { $encoder addPoint $via_x $y }
  $encoder addTechVia $via
  $encoder addITerm $diode_pin
  $encoder end
  odb::delete_dbWireEncoder $encoder
  puts "SCHEDULED_ANTENNA_ECO $net_name $name [$diode getLocation] junction=$junction via=$via_x,$y"
}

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

# The independent DRC reported a narrow li1 connection over this NAND output.
set wire [[$block findNet _12017_] getWire]
set junction [li1_via_junction $wire 539350 237830]
set encoder [odb::new_dbWireEncoder]
$encoder append $wire
$encoder newPath $junction
$encoder addRect -115 -85 115 85
$encoder end
odb::delete_dbWireEncoder $encoder
puts "SCHEDULED_LI1_ECO _12017_ 539350 237830 junction=$junction"

check_placement -verbose
if {![design_is_routed -verbose]} { error "Unrouted signal" }
# Retain the candidate for inspection even if a subsequent physics check fails.
write_db /eco/candidate.odb
write_def /eco/candidate.def
set failed [check_antennas -report_file /eco/antenna.rpt]
drt::check_drc -box {388000 236000 542000 372000} -output_file /eco/local-drc.rpt
if {$failed || [file size /eco/local-drc.rpt] != 0} {
  error "Antenna or local DRC violations remain"
}
