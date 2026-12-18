# Run through timing/run.sh in a dedicated scratch directory. The ODB is read only.
set proj [file dirname [file dirname [file normalize [info script]]]]
source $proj/timing/reset.tcl
set dir [file normalize "$env(SKY130A)/libs.ref"]
set std "$dir/sky130_fd_sc_hd/lib"
set sram "$proj/lib"
set db "$proj/odb/morphcore_soc.odb"
set ::env(LEAF) 1
proc opt {n d} {if {$n eq "LEAF"} {return 1}; return $d}
set corners {TT tt_025C_1v80 SS ss_100C_1v60 FF ff_n40C_1v95}
set label replay
proc libraries {order} {
  global proj corners std sram libs
  foreach corner $order {
    set suffix [dict get $corners $corner]
    set libs($corner) [list $std/sky130_fd_sc_hd__${suffix}.lib $sram/sram22_256x32m4w8_${suffix}.lib]
    if {[info exists ::env(LEAF)] && $::env(LEAF) ne "0"} {lappend libs($corner) $proj/lib/morph_leaf_x32_$corner.lib}
    foreach lib $libs($corner) {read_liberty $lib}
  }
}
proc scenes {order spef} {
  global libs
  read_spef -name parasitics $spef
  foreach corner $order {define_scene $corner -liberty $libs($corner) -spef parasitics}
  foreach corner $order {
    set_scene $corner
    set_propagated_clock [all_clocks]
  }
}
proc reports {prefix order} {
  foreach corner $order {
    set_scene $corner
    puts "B01_METRICS $prefix $corner setup_wns=[sta::worst_slack -scene $corner -max] setup_tns=[sta::total_negative_slack -scene $corner -max] hold_wns=[sta::worst_slack -scene $corner -min] hold_tns=[sta::total_negative_slack -scene $corner -min]"
    flush stdout
    report_check_types -scenes $corner -max_slew -max_capacitance -max_fanout -violators -digits 9 -no_line_splits > ./$prefix-$corner-electrical.rpt
    foreach delay {max min} {
      report_checks -scenes $corner -path_delay $delay -slack_max 0 -sort_by_slack -format end -group_path_count 300000 -endpoint_path_count 1 -digits 9 -no_line_splits > ./$prefix-$corner-$delay-violators.rpt
    }
  }
}

set sfx_io {TT tt_tt_025C_1v80_3v30 SS ss_ss_100C_1v60_3v00 FF ff_ff_n40C_1v95_5v50}
set sfx_hvl {TT tt_025C_3v30_lv1v80 SS ss_100C_3v00_lowhv1v65_lv1v60 FF ff_n40C_5v50_lv1v95}
set order [opt ORDER {TT SS FF}]
libraries $order
foreach c $order {
 set io "$dir/sky130_fd_io/lib/sky130_fd_io__top_gpiov2_[dict get $sfx_io $c].lib"
 set hvl "$dir/sky130_fd_sc_hvl/lib/sky130_fd_sc_hvl__[dict get $sfx_hvl $c].lib"
 foreach lib [list $io $hvl] {read_liberty $lib; lappend libs($c) $lib}
}
read_db $db
insert_frame_reset sky130_fd_sc_hd__buf_16 u_resetbuf rst_ni frame_rst_core
read_sdc $proj/sdc/frame_timing.sdc
set_propagated_clock [all_clocks]
scenes $order combined.spef
report_parasitic_annotation -name parasitics -report_unannotated > ./$label-annotation.rpt
reports $label $order
source $proj/timing/leaf_report.tcl
foreach corner $order {
 set_scene $corner
 report_check_types -scenes $corner -min_pulse_width -min_period -max_skew -recovery -removal -clock_gating_setup -clock_gating_hold -violators -digits 9 -no_line_splits > ./$label-$corner-extra.rpt
 if {[opt LEAF 0]} {check_leaf_interfaces $corner}
 if {[opt SDF 0] && $corner in [opt SDFVIEWS TT]} {
   write_sdf -scene $corner -include_typ -digits 6 -no_timestamp ./$label-$corner.sdf
 }
 check_setup -verbose > ./$label-$corner-check.rpt
 foreach delay {max min} {
  set file ./$label-$corner-$delay
  report_checks -scenes $corner -path_delay $delay -sort_by_slack -group_path_count 10 -format full_clock_expanded -fields {input_pins slew capacitance fanout net} -digits 6 > $file-paths.rpt
  report_checks -scenes $corner -from [get_ports {rst_ni gpio_i[*] uart_rx_i}] -path_delay $delay -sort_by_slack -group_path_count 100 -format full_clock_expanded -fields {input_pins slew capacitance net} -digits 6 > $file-inputs.rpt
  report_checks -scenes $corner -to [get_ports {gpio_o[*] uart_tx_o}] -path_delay $delay -sort_by_slack -group_path_count 10 -format full_clock_expanded -fields {input_pins slew capacitance net} -digits 6 > $file-outputs.rpt
 }
 report_clock_skew -setup -digits 6 > ./$label-$corner-skew.rpt
}
source $proj/timing/map_violations.tcl
map_violations $label $order
puts "STA replay finished"
