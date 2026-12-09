read_liberty /flow/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /project/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_db /design/5_1_grt.odb
read_sdc /design/4_cts.sdc
set block [ord::get_db_block]
if {[$block getName] ne "morphcore_soc"} { error "Unexpected top" }
puts "CLOCKS [get_full_name [get_clocks core_clock]]"
check_setup -verbose > /proof/constraint-coverage.rpt
set count 0
foreach inst [$block getInsts] {
  if {[[$inst getMaster] getName] ne "sram22_256x32m4w8"} { continue }
  foreach {pin rail} {vdd VDD vss VSS} {
    set ip [$inst findITerm $pin]
    if {$ip eq "NULL" || [$ip getNet] eq "NULL" || [[$ip getNet] getName] ne $rail} {
      error "SRAM pin [$inst getName]/$pin lacks $rail"
    }
    puts "MACRO_TERMINAL [$inst getName]/$pin $rail"
  }
  incr count
}
if {$count != 13} { error "Unexpected SRAM count $count" }
source /project/physical/soc_sky130hd/align-row-power.tcl
if {$::env(FIX_ROW_POLARITY)} {check_placement -verbose}
set issues {}
foreach rail {VDD VSS} {
  set term [$block findBTerm $rail]
  if {$term eq "NULL" || ![llength [$term getBPins]] || [[$term getNet] getName] ne $rail} {
    error "Missing top supply access $rail"
  }
  if {[catch {check_power_grid -net $rail -error_file /proof/$rail-errors.rpt} message]} {
    lappend issues $rail
    puts "GRT_GRID_FAILED $rail $message"
  } else {puts "GRT_GRID_PASSED $rail"}
}
if {[llength $issues]} {error "Supply connectivity failures $issues"}
if {$::env(FIX_ROW_POLARITY)} {write_db /proof/row-aligned.odb}
puts "GRT_GRID_AUDIT_COMPLETED $count"
