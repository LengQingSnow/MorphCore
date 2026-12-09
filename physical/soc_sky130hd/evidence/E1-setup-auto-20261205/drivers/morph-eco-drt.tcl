source /drivers/morph-eco-load.tcl
set b [ord::get_db_block]
read_guides $out/merged.guide
set f [open $out/reroute-net-names.txt r]
set names [split [string trim [read $f]] \n]
close $f
foreach inst [$b getInsts] {
  if {[[$inst getMaster] getName] ne "sram22_256x32m4w8"} {continue}
  foreach term [$inst getITerms] {
    if {[regexp -nocase {^(clk|clock)} [[$term getMTerm] getName]]} {continue}
    set n [$term getNet]
    if {$n eq "NULL" || [$n getSigType] in {POWER GROUND CLOCK}} {continue}
    if {[llength [$n getITerms]] + [llength [$n getBTerms]] >= 2} {
      lappend names [$n getName]
    }
  }
}
set supplemental /drivers/retired-pin-access-nets.txt
if {[file exists $supplemental]} {
  set f [open $supplemental r]
  foreach name [split [string trim [read $f]] \n] {
    if {[$b findNet $name] ne "NULL"} {lappend names $name}
  }
  close $f
}
set names [lsort -unique $names]
puts "ECO_DRT_ROUTE_NETS [llength $names]"
foreach name $names {
  set n [$b findNet $name]
  if {$n eq "NULL" || ![llength [$n getGuides]]} {error "Missing ECO guide for $name"}
  set wire [$n getWire]
  if {$wire ne "NULL"} {odb::dbWire_destroy $wire}
}
set_debug_level DRT report 1
detailed_route -single_step_dr -output_drc $out/eco-drc.rpt -drc_report_iter_step 1 -verbose 1
# The first incremental step routes dirty nets whose wires were removed.
drt::step_dr 5 0 3 8 16 16 0.95 3 1
set count [detailed_route_num_drvs]
puts "ECO_DRT_INITIAL_DRC $count"
for {set step 1} {$count > 0 && $step <= 4} {incr step} {
  drt::step_dr 5 -$step 3 8 24 16 0.95 0 1
  set count [detailed_route_num_drvs]
  puts "ECO_DRT_REPAIR $step $count"
  flush stdout
}
drt::step_end
set count [detailed_route_num_drvs]
puts "ECO_DRT_FINAL_DRC $count"
set unrouted {}
foreach name $names {
  set n [$b findNet $name]
  if {[$n getWire] eq "NULL"} {lappend unrouted $name}
}
puts "ECO_UNROUTED_CHANGED [llength $unrouted]"
set connectivity [design_is_routed]
puts "ECO_CONNECTIVITY $connectivity"
if {!$connectivity || [llength $unrouted]} {error "Incremental ECO did not route every changed net"}
write_db $out/routed.tmp.odb
file rename $out/routed.tmp.odb $out/routed.odb
puts "ECO_DRT_SAVED"
