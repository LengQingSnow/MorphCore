# Targeted antenna ECO for the two constant SRAM address nets in the subsystem.
set_thread_count 4
set e /morphcore/experiments/sram22_array_int8
set inputs $e/artifacts_subsystem/results/sky130hd/morphcore_npu_subsystem/tt_10ns
read_db $inputs/5_2_route.odb
source $e/find_sram.tcl
set macro [morphcore_sram_instance]
if {[$macro getOrient] ne "R90" || [$macro getLocation] ne "100000 200000"} {
  error "Unexpected SRAM macro placement"
}
set db [ord::get_db]
set block [ord::get_db_block]
set tech [$db getTech]
set met1 [$tech findLayer met1]
set li1_via [$tech findVia L1M1_PR_MR]
if {$li1_via eq "NULL"} { error "Missing local-interconnect via L1M1_PR_MR" }
if {[$block getDbUnitsPerMicron] != 1000} { error "Unexpected DBU scale" }

# start point and short jog are in DBU. Cell origins are also on placement sites.
foreach {bit net_name tie_name tie_y orient pin_y jog_x track_y} {
  3 net908 u_npu.u_npu.u_sram.u_mem_909 353600 R0 354280 392150 354790
  5 net910 u_npu.u_npu.u_sram.u_mem_911 340000 MX 342080 392610 341530
} {
  set macro_pin [$macro findITerm [format {addr[%d]} $bit]]
  set net [$macro_pin getNet]
  set tie [$block findInst $tie_name]
  if {[$net getName] ne $net_name || $tie eq "NULL" ||
      [[$tie getMaster] getName] ne "sky130_fd_sc_hd__conb_1" ||
      [[[$tie findITerm LO] getNet] getName] ne $net_name ||
      [llength [$net getBTerms]] != 0} {
    error "Unexpected connectivity for SRAM addr\[$bit\]"
  }
  set tie_pin [$tie findITerm LO]
  set diodes {}
  foreach pin [$net getITerms] {
    if {$pin eq $macro_pin || $pin eq $tie_pin} { continue }
    set inst [$pin getInst]
    if {[[$inst getMaster] getName] ne "sky130_fd_sc_hd__diode_2"} {
      error "Unexpected load [$pin getName] on $net_name"
    }
    lappend diodes $inst
  }
  if {[llength $diodes] != 5} { error "Unexpected diode count on $net_name" }

  # Keep the tie logic and SRAM load. The five diode stubs were on the long route.
  odb::dbWire_destroy [$net getWire]
  foreach diode $diodes { odb::dbInst_destroy $diode }
  set tie_x 394680
  place_inst -name $tie_name -location [list 394.68 [expr {$tie_y / 1000.0}]] \
    -orientation $orient -status FIRM
  if {[$tie getLocation] ne "$tie_x $tie_y"} { error "Unexpected snapped tie placement" }

  set wire [odb::dbWire_create $net]
  set encoder [odb::new_dbWireEncoder]
  $encoder begin $wire
  $encoder newPath $met1 ROUTED
  $encoder addPoint 391510 $pin_y 0
  $encoder addITerm $macro_pin
  $encoder addPoint $jog_x $pin_y
  $encoder addPoint $jog_x $track_y
  $encoder addPoint [expr {$tie_x + 1150}] $track_y
  $encoder addTechVia $li1_via
  $encoder addITerm $tie_pin
  $encoder end
  odb::delete_dbWireEncoder $encoder
  puts "ECO $net_name addr\[$bit\] tie=[$tie getLocation] met1_dbu=[expr {$tie_x + 1150 - 391510 + abs($track_y - $pin_y)}]"
}
check_placement -verbose
if {![design_is_routed -verbose]} { error "Connectivity check found unrouted signals" }
foreach net_name {net908 net910} {
  if {[check_antennas -net $net_name -report_file /eco/$net_name-antenna.rpt]} {
    error "Antenna violation remains on $net_name"
  }
}
if {[check_antennas -report_file /eco/antenna.rpt]} { error "Antenna violations remain" }
# Geometry check includes clearance around both moved cells and their short routes.
drt::check_drc -box {387000 337000 406000 361000} -output_file /eco/local-drc.rpt
write_db /eco/candidate.odb
write_def /eco/candidate.def
