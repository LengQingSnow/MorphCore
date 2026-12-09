set base $::env(MORPH_RESUME_BOARD)
set out /out
set stage /orfs-flow/flow/platforms/sky130hd
read_liberty $stage/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_db $base
read_sdc $::env(E1_OVERNIGHT_SDC)
source $stage/setRC.tcl
set b [ord::get_db_block]
if {$b eq "NULL" || [$b getName] ne "morphcore_soc"} {error "Unexpected checkpoint design"}
set wires 0
set guides 0
foreach n [$b getNets] {
  if {[$n getWire] ne "NULL"} {incr wires}
  if {[llength [$n getGuides]]} {incr guides}
}
if {$wires < 50000 || $guides < 50000} {error "Saved checkpoint is missing the detailed wires or guides"}
puts "RESUME_CHECKPOINT_OK design=[$b getName] routed_nets=$wires guided_nets=$guides connectivity=[design_is_routed]"
if {$::env(MORPH_RESUME_ACTION) eq "verify"} {exit}
set_propagated_clock [all_clocks]
set_routing_layers -signal met1-met5 -clock met3-met5
set n $::env(MORPH_RESUME_NEXT)
if {![string is integer -strict $n] || $n < 1} {error "Invalid round number"}
set prefix $out/round-$n
if {[file exists $prefix.odb]} {error "Round $n already exists"}
set_debug_level DRT report 1
detailed_route -single_step_dr -no_pin_access -output_drc $prefix-route.rpt -drc_report_iter_step 1 -verbose 1
# Rebuild marker data from the reopened routed geometry, then run one repair step.
drt::step_dr 5 0 1 8 16 16 0.95 3 1
puts "RESUME_MARKERS_BEFORE $n [detailed_route_num_drvs]"
flush stdout
set offset [expr {-($n % 5)}]
drt::step_dr 5 $offset 3 8 24 16 0.95 0 1
set violations [detailed_route_num_drvs]
drt::step_end
if {![design_is_routed]} {error "Connectivity check failed after repair round $n"}
write_db $prefix.tmp.odb
file rename $prefix.tmp.odb $prefix.odb
puts "RESUME_ROUND_SAVED $n $violations"
