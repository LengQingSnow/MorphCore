set platform /orfs-flow/flow/platforms/sky130hd
read_lef $platform/lef/sky130_fd_sc_hd.tlef
read_lef /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8.lef
read_liberty /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8_tt_025C_1v80.lib
read_def /trial/probe.def
set b [ord::get_db_block]
if {[llength [$b getInsts]] != 1} {error "expected one macro"}
set inst [lindex [$b getInsts] 0]
foreach {pin net} {vdd VDD vss VSS} {
  set it [$inst findITerm $pin]
  if {$it eq "NULL" || [$it getNet] eq "NULL" || [[$it getNet] getName] ne $net} {
    error "Incorrect macro rail for $pin"
  }
  puts "MACRO_RAIL $pin $net"
  set code [catch {check_power_grid -net $net -error_file /trial/pdn-$net-errors.rpt} result]
  puts "POWER_RESULT $net code=$code value=$result"
}
