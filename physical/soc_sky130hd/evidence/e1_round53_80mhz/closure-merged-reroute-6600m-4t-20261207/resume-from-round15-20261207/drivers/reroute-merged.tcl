set out /closure
set pdk /orfs-flow/flow/platforms/sky130hd
set macro /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_liberty $pdk/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty $macro

if {[info exists ::env(MORPHCORE_EXTENSION_START)]} {
  read_db $out/native-final.odb
} elseif {[info exists ::env(MORPHCORE_SEED_ODB)]} {
  read_db $::env(MORPHCORE_SEED_ODB)
} else {
  read_db /input/detailed-input.odb
}
read_sdc /input/clock.sdc
source $pdk/setRC.tcl
set_propagated_clock [all_clocks]
set_routing_layers -signal met1-met5 -clock met3-met5
set block [ord::get_db_block]
if {$block eq "NULL" || [$block getName] ne "morphcore_soc"} {error "Unexpected detailed-routing input"}

if {![info exists ::env(MORPHCORE_EXTENSION_START)]} {
  set guides 0
  set wires 0
  foreach net [$block getNets] {
    if {[$net isSpecial] || [$net getSigType] in {POWER GROUND}} {continue}
    if {[llength [$net getGuides]]} {incr guides}
    if {[$net getWire] ne "NULL"} {incr wires}
  }
  puts "REROUTE_INPUT design=[$block getName] guided_nets=$guides detailed_signal_wires=$wires"
  if {[info exists ::env(MORPHCORE_START_ROUND)]} {
    if {$guides != 69123 || $wires != 69123 || ![design_is_routed]} {error "Routed checkpoint is incomplete"}
    source /drivers/route-resume-native.tcl
    exit
  }
  if {$guides != 69123 || $wires != 0} {error "Expected the archived pre-DRT merged input"}
  source /drivers/route-native.tcl
  exit
}

set first $::env(MORPHCORE_EXTENSION_START)
if {![design_is_routed]} {error "Native checkpoint connectivity failed"}
set ext $out/extension
file mkdir $ext/snapshots
set_debug_level DRT snapshot 1
detailed_route_debug -snapshot_dir $ext/snapshots
set end_iter [expr {120 - $first}]
exec python3 -B -u /drivers/watch-extension.py $first [pid] >@ stdout 2>@ stderr &
puts "EXTENSION_NATIVE_START first=$first end_limit=120"
flush stdout
detailed_route -no_pin_access -output_drc $ext/route-drc.rpt -drc_report_iter_step 1 -droute_end_iter $end_iter -or_seed 0 -verbose 1
set count [detailed_route_num_drvs]
set iter -1
foreach snap [glob -nocomplain $ext/snapshots/drt_iter*.odb] {
  if {[regexp {drt_iter([0-9]+)\.odb$} $snap -> j] && $j > $iter} {
    set iter $j
  }
}
set last [expr {$first + $iter}]
if {$iter < 0 || $last > 120} {error "Invalid extension snapshot range"}
puts "EXTENSION_RESULT $last $count [design_is_routed]"
write_db $out/final.tmp.odb
file rename $out/final.tmp.odb $out/final.odb
