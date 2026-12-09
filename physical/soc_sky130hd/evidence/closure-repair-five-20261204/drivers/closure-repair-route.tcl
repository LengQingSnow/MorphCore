set base $::env(CLOSURE_BRANCH)
set stage $base/work/results/sky130hd/morphcore_soc/serial_m_rim_north_eco_10ns
set flow /orfs-flow/flow
set platform $flow/platforms/sky130hd
read_liberty $platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
if {[info exists ::env(CLOSURE_STA_DB)]} {
  read_db $::env(CLOSURE_STA_DB)
} else {
  read_db $stage/5_1_grt.odb
}
read_sdc $stage/4_cts.sdc
source $platform/setRC.tcl
set_propagated_clock [all_clocks]
set_routing_layers -signal met1-met5 -clock met3-met5
if {[info exists ::env(CLOSURE_STA_DB)]} {
  puts "CLOSURE_CONNECTIVITY [design_is_routed]"
  define_process_corner -ext_model_index 0 X
  extract_parasitics -ext_model_file $platform/rcx_patterns.rules
  set spef /tmp/closure-[pid].spef
  write_spef $spef
  read_spef $spef
  file delete -- $spef
  report_worst_slack -max -digits 6
  report_worst_slack -min -digits 6
  report_tns -max -digits 6
  report_tns -min -digits 6
  report_wire_length -detailed_route -summary
  report_power -digits 6
  puts "CLOSURE_STA_DONE"
  exit
}
set block [ord::get_db_block]
set grid [$block getGCellGrid]
if {$grid ne "NULL"} {
  set units [$block getDbUnitsPerMicron]
  set xs [$grid getGridX]
  set ys [$grid getGridY]
  set tech [ord::get_db_tech]
  set out [open $base/grt-hotspots.tsv w]
  puts $out "layer\tx_dbu\ty_dbu\tusage\tcapacity"
  foreach layer {met1 met2 met3 met4 met5} {
    set tech_layer [$tech findLayer $layer]
    for {set i 0} {$i < [llength $xs]} {incr i} {
      set x [lindex $xs $i]
      if {$x < 900*$units || $x >= 1300*$units} {continue}
      for {set j 0} {$j < [llength $ys]} {incr j} {
        set y [lindex $ys $j]
        if {$y < 600*$units || $y >= 900*$units} {continue}
        puts $out "$layer\t$x\t$y\t[$grid getUsage $tech_layer $i $j]\t[$grid getCapacity $tech_layer $i $j]"
      }
    }
  }
  close $out
}
if {[info exists ::env(CLOSURE_GRT_ONLY)]} {exit}
file mkdir $base/snapshots
set_debug_level DRT snapshot 1
detailed_route_debug -snapshot_dir $base/snapshots
set order_options {-or_seed 0}
if {[file tail $base] eq "E8"} {set order_options {-or_seed 42 -or_k 1}}
puts "CLOSURE_ITERATION_BUDGET 5"
puts "CLOSURE_ROUTE_ORDER_OPTIONS $order_options"
detailed_route -output_drc $base/route_drc.rpt -drc_report_iter_step 1 -droute_end_iter 5 {*}$order_options -verbose 1
puts "CLOSURE_FINAL_DRC [detailed_route_num_drvs]"
puts "CLOSURE_CONNECTIVITY [design_is_routed]"
write_db $base/snapshots/final.odb
