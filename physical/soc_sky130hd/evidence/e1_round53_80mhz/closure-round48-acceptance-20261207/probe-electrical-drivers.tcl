set f /orfs-flow/flow/platforms/sky130hd
read_liberty $f/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_db /candidate/6_final.odb
read_sdc /candidate/6_final.sdc
source $f/setRC.tcl
set_propagated_clock [all_clocks]
read_spef /candidate/6_final.spef

proc measure {label} {
  puts "DRIVER_PROBE_START $label"
  report_worst_slack -max -digits 6
  report_worst_slack -min -digits 6
  report_check_types -max_slew -max_capacitance -violators -digits 6
  puts "DRIVER_PROBE_END $label"
}

measure BASELINE
foreach inst {wire30 load_slew63} {
  foreach drive {2 4 8} {
    replace_cell $inst sky130_fd_sc_hd__clkbuf_$drive
    measure ${inst}_X${drive}
  }
  replace_cell $inst sky130_fd_sc_hd__clkbuf_1
}
measure RESTORED
