set out /out/guided-a-20261204
set flow /orfs-flow/flow
read_liberty $flow/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_db /out/candidate-upper.odb
read_sdc /checkpoint/4_cts.sdc
source $flow/platforms/sky130hd/setRC.tcl
set_propagated_clock [all_clocks]
set_routing_layers -signal met1-met5 -clock met3-met5
read_guides $out/guide-a.guide
set mode $::env(GUIDED_RIPUP_TEST)
set block [ord::get_db_block]
foreach name {_032950_ _033129_ _033130_} {
    set n [$block findNet $name]
    set wire [$n getWire]
    if {$wire eq "NULL"} {error "Missing wire $name"}
    odb::dbWire_destroy $wire
    puts "ONLY_SELECTED_WIRE_CLEARED $name"
}
file mkdir $out/mode-3-snapshots
set_debug_level DRT snapshot 1
detailed_route_debug -snapshot_dir $out/mode-3-snapshots
set_debug_level DRT report 1
detailed_route -single_step_dr -no_pin_access -output_drc $out/mode-$mode-drt.rpt -drc_report_iter_step 1 -verbose 1
set start [clock seconds]
drt::step_dr 5 0 3 8 16 16 0.95 $mode 1
puts "STEP_RESULT $mode [expr {[clock seconds]-$start}] [detailed_route_num_drvs]"
flush stdout
drt::step_end
write_db $out/mode-$mode-final.odb
drt::check_drc -box {1244800 721400 1249400 723100} -output_file $out/mode-$mode-after-a.rpt
drt::check_drc -box {1249000 733000 1256000 739000} -output_file $out/mode-$mode-after-net14100.rpt
write_def /tmp/guided-mode-after.def
exec python3 /out/guided-compare-def.py /out/after-upper.def /tmp/guided-mode-after.def $out/mode-$mode-wires.json
puts "GUIDED_MODE_PROBE_COMPLETE $mode"
