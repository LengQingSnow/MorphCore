# Incremental routing keeps the multi-million-micron route intact for one or
# two small SRAM data nets newly pushed over the limit by actual route guides.
set b [ord::get_db_block]; set dbu [$b getDbUnitsPerMicron]
proc closure_check_padding_after_eco {} {
  if {[catch {check_placement -verbose} placement_error]} {
    if {$::env(CELL_PAD_IN_SITES_DETAIL_PLACEMENT) == 0} {error $placement_error}
    puts "CLOSURE_GRT_PADDING_RETRY: relegalizing with the same padding inside the incremental route transaction"
    ::morphcore_detailed_placement -use_diamond_legalizer -max_displacement {500 550}
    set ::env(FIX_ROW_POLARITY) 1
    source /morphcore/physical/soc_sky130hd/align-row-power.tcl
    check_placement -verbose
  }
}
set cells [dict create]
foreach c [get_cells -hierarchical -filter {ref_name == sram22_256x32m4w8}] {
  dict set cells [string map [list "\\" ""] [get_full_name $c]] $c
}
set geometry [dict create]
foreach inst [$b getInsts] {
  if {[[$inst getMaster] getName] eq "sram22_256x32m4w8"} {
    dict set geometry [string map [list "\\" ""] [$inst getName]] $inst
  }
}
# Flipping a cell to align its power rails moves the signal pins within its
# unchanged bounding box. Let FastRoute observe the orientation modification.
global_route -start_incremental
set ::env(FIX_ROW_POLARITY) 1
source /morphcore/physical/soc_sky130hd/align-row-power.tcl
closure_check_padding_after_eco
global_route -end_incremental -congestion_report_file "$::env(REPORTS_DIR)/5_row_polarity_congestion.rpt"
set repaired [dict create]
for {set pass 0} {$pass < 5} {incr pass} {
  estimate_parasitics -global_routing
  set report "$::env(REPORTS_DIR)/5_slew_cleanup_$pass.rpt"
  report_check_types -max_slew -violators -digits 6 > $report
  set stream [open $report r]; set lines [split [read $stream] "\n"]; close $stream
  set offenders {}
  foreach line $lines {
    if {[string first "(VIOLATED)" $line] < 0} {continue}
    set full [lindex [regexp -all -inline {\S+} $line] 0]
    set slash [string last / $full]
    set inst_name [string range $full 0 [expr {$slash-1}]]
    set port [string range $full [expr {$slash+1}] end]
    if {![dict exists $cells $inst_name]} {error "New standard-cell transition failure: $full"}
    if {![regexp {^(dout|din|wmask|addr)\[[0-9]+\]$|^(we|ce)$} $port]} {error "Unexpected macro transition on $full"}
    if {[dict exists $repaired $full]} {error "Previous buffer did not repair $full"}
    lappend offenders [list $inst_name $port $full]
  }
  if {![llength $offenders]} {
    puts "SOC_INCREMENTAL_SLEW_CLEAN repaired=[dict size $repaired] passes=$pass"; break
  }
  if {$pass == 4} {error "SRAM data transition limits remain after four passes"}
  global_route -start_incremental
  foreach entry $offenders {
    lassign $entry inst_name port full
    set i [dict get $geometry $inst_name]; set t [$i findITerm $port]
    lassign [$t getAvgXY] valid xx yy
    if {!$valid || [$i getOrient] ne "R90"} {error "Cannot place buffer at $full"}
    set loc [list [expr {double([[$i getBBox] xMax])/$dbu + 8.0}] [expr {double($yy)/$dbu}]]
    set target ""
    foreach pin [get_pins -of_objects [dict get $cells $inst_name]] {
      if {[get_name $pin] eq $port} {set target $pin; break}
    }
    if {$target eq ""} {error "Cannot identify $full for timing buffer"}
    set n [dict size $repaired]
    if {[$t getIoType] eq "INPUT"} {
      insert_buffer -buffer_cell sky130_fd_sc_hd__buf_8 -load_pins $target -location $loc -buffer_name SRAM_DATA_ECO_$n -net_name SRAM_DATA_NET_$n
    } else {
      insert_buffer -buffer_cell sky130_fd_sc_hd__buf_8 -net [get_nets -of_objects $target] -location $loc -buffer_name SRAM_OUT_ECO_$n -net_name SRAM_OUT_NET_$n
    }
    dict set repaired $full 1
    puts "SOC_INCREMENTAL_SLEW_ECO pass=$pass endpoint=$full location=$loc"
  }
  global_connect
  detailed_placement
  set ::env(FIX_ROW_POLARITY) 1
  source /morphcore/physical/soc_sky130hd/align-row-power.tcl
  closure_check_padding_after_eco
  global_route -end_incremental -congestion_report_file "$::env(REPORTS_DIR)/5_slew_congestion_$pass.rpt"
}
set ::env(FIX_ROW_POLARITY) 0
source /morphcore/physical/soc_sky130hd/align-row-power.tcl
if {$mismatches != 0} {error "Row polarity violations persist after repairing signal endpoints"}
