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
write_guides $out/guide-a-readback.guide
write_def /tmp/guided-before.def
puts "GUIDES_LOADED [design_is_routed]"
flush stdout
detailed_route -single_step_dr -no_pin_access -output_drc $out/probe-drt.rpt -drc_report_iter_step 1 -verbose 1
puts "INIT_RETURNED [design_is_routed]"
flush stdout
drt::step_end
puts "INIT_STATE_EXPORTED [design_is_routed]"
flush stdout
write_def /tmp/guided-exported.def
exec python3 /out/guided-compare-def.py /tmp/guided-before.def /tmp/guided-exported.def $out/finalized-init-wire-diff.json
puts "INIT_STATE_PROBE_COMPLETE"
