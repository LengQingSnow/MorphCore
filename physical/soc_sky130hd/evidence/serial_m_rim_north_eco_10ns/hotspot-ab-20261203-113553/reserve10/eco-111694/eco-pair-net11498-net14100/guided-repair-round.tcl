set out /out/guided-a-20261204
set flow /orfs-flow/flow
read_liberty $flow/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
set run $out/five
set number $::env(GUIDED_ROUND)
if {![string is integer -strict $number] || $number<1 || $number>5} {error "Unexpected repair round"}
if {$number==1} {
    set name $::env(GUIDED_BASE)
    if {$name ni {narrow-a-final.odb mode-3-final.odb}} {error "Unapproved starting ODB"}
    set input $out/$name
} else {
    set input $run/round-[expr {$number-1}].odb
}
read_db $input
read_sdc /checkpoint/4_cts.sdc
source $flow/platforms/sky130hd/setRC.tcl
set_propagated_clock [all_clocks]
set_routing_layers -signal met1-met5 -clock met3-met5
set_debug_level DRT report 1
detailed_route -single_step_dr -no_pin_access -output_drc $run/round-$number-route.rpt -drc_report_iter_step 1 -verbose 1
puts "REPAIR_MARKER_PREPARATION $number [clock seconds]"
flush stdout
# Rebuild the marker table from the complete, already-routed input ODB.
drt::step_dr 5 0 1 8 16 16 0.95 3 1
puts "REPAIR_BEGIN $number [detailed_route_num_drvs] [clock seconds]"
flush stdout
set offset [expr {-($number%5)}]
# Revisit violation windows with shifted boundaries. Do not remove complete nets.
drt::step_dr 5 $offset 3 8 24 16 0.95 0 1
set count [detailed_route_num_drvs]
puts "REPAIR_RETURNED $number $count [clock seconds]"
drt::step_end
if {![design_is_routed]} {error "Round $number left unmatched nets or no route"}
write_db $run/round-$number.tmp.odb
file rename $run/round-$number.tmp.odb $run/round-$number.odb
drt::check_drc -box {1244800 721400 1249400 723100} -output_file $run/round-$number-a.rpt
drt::check_drc -box {1249000 733000 1256000 739000} -output_file $run/round-$number-net14100.rpt
puts "REPAIR_ROUND_COMPLETE $number $count [clock seconds]"
