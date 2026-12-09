set platform /orfs-flow/flow/platforms/sky130hd
read_liberty $platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_db /checkpoint/round-53.odb
read_sdc /checkpoint/clock.sdc
source $platform/setRC.tcl
set_propagated_clock [all_clocks]
set_routing_layers -signal met1-met5 -clock met3-met5
set b [ord::get_db_block]
set report [open /out/source-geometry.tsv w]
puts $report "BLOCK\t[$b getName]\t[$b getDbUnitsPerMicron]\t[llength [$b getInsts]]\t[llength [$b getNets]]\t[design_is_routed]"
set net_wires 0
set net_guides 0
foreach n [$b getNets] {
  if {[$n getWire] ne "NULL"} {incr net_wires}
  if {[llength [$n getGuides]]} {incr net_guides}
}
puts $report "NETS\t$net_wires\t$net_guides"
foreach i [$b getInsts] {
  if {[[$i getMaster] getName] ne "sram22_256x32m4w8"} {continue}
  set box [$i getBBox]
  puts $report "MACRO\t[$i getName]\t[$i getOrient]\t[$box xMin]\t[$box yMin]\t[$box xMax]\t[$box yMax]"
}
foreach n {net9436 net7617 net2460 net13290 net14506 net2459 net2464 SRAM_CLK_LEAF_2_OUT14303 SRAM_CLK_LEAF_9_OUT14310 SRAM_CLK_LEAF_8_OUT14309} {
  set obj [$b findNet $n]
  if {$obj eq "NULL"} {puts $report "MISSING\t$n"; continue}
  foreach term [$obj getITerms] {
    set i [$term getInst]
    puts $report "ENDPOINT\t$n\t[$i getName]\t[[$i getMaster] getName]\t[[$term getMTerm] getName]\t[$term getIoType]\t[$term getAvgXY]"
  }
}
close $report
write_def /tmp/round53-readonly.def
puts "READONLY_ODB_INSPECTION_DONE"
