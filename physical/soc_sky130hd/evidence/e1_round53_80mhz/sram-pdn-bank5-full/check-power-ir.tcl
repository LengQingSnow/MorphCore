set platform /orfs-flow/flow/platforms/sky130hd
read_lef $platform/lef/sky130_fd_sc_hd.tlef
read_lef /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8.lef
read_liberty $platform/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_def /trial/bank5.def
source $platform/setRC.tcl
set insts [[ord::get_db_block] getInsts]
if {[llength $insts] != 1} {error "Expected one macro"}
set inst [lindex $insts 0]
foreach {pin net} {vdd VDD vss VSS} {
  set it [$inst findITerm $pin]
  if {$it eq "NULL" || [$it getNet] eq "NULL" || [[$it getNet] getName] ne $net} {
    error "Incorrect macro rail for $pin"
  }
  set code [catch {check_power_grid -net $net -error_file /trial/pdn-$net-errors.rpt} result]
  puts "POWER_RESULT $net code=$code value=$result"
}
puts "IR_TEST_MODEL fixed_macro_power_w=0.0018 vdd_v=1.80 nominal_current_a=0.001"
set_pdnsim_inst_power -inst [$inst getName] -power 0.0018
foreach {net x y volts} {VDD 1377.0 745.28 1.80 VSS 1684.64 758.88 0.0} {
  set path /trial/$net-vsrc.csv
  set f [open $path w]
  puts $f "$x,$y,1.0,$volts"
  close $f
  set_pdnsim_net_voltage -net $net -voltage $volts
  set code [catch {analyze_power_grid -net $net -vsrc $path -voltage_file /trial/$net-voltage.rpt} result]
  puts "IR_RESULT $net code=$code value=$result"
}
