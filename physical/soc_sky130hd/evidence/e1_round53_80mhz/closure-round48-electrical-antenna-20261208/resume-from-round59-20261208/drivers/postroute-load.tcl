set out /closure
set platform /orfs-flow/flow/platforms/sky130hd
set physical /morphcore/physical/soc_sky130hd
set macro /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8
read_liberty $platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty ${macro}_tt_025C_1v80.lib
read_db $::env(CLOSURE_ODB)
read_sdc /acceptance/6_final.sdc
source $platform/setRC.tcl
set_propagated_clock [all_clocks]
set_routing_layers -signal met1-met5 -clock met3-met5
set_global_routing_layer_adjustment met1-met5 0.0
set block [ord::get_db_block]

proc closure_stage {stage} {
  set fd [open /closure/stage.txt w]
  puts $fd $stage
  close $fd
  puts "CLOSURE_STAGE $stage"
  flush stdout
}

proc closure_measures {prefix} {
  report_worst_slack -max -digits 6
  report_tns -max -digits 6
  report_worst_slack -min -digits 6
  report_tns -min -digits 6
  report_check_types -max_slew -max_capacitance -violators -digits 6 > /closure/$prefix-electrical.rpt
}

proc closure_extract {name} {
  global platform
  define_process_corner -ext_model_index 0 X
  extract_parasitics -ext_model_file $platform/rcx_patterns.rules
  write_spef /closure/$name.spef
  read_spef /closure/$name.spef
  set_propagated_clock [all_clocks]
}

proc closure_antennas {name} {
  check_antennas -report_file /closure/$name-antenna.rpt
}

proc closure_save {name} {
  write_db /closure/$name.tmp.odb
  file rename /closure/$name.tmp.odb /closure/$name.odb
}
