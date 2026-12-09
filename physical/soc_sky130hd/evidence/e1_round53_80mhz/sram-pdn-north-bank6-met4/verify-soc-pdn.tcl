set tech /orfs-flow/flow/platforms/sky130hd
read_lef $tech/lef/sky130_fd_sc_hd.tlef
read_lef $tech/lef/sky130_fd_sc_hd_merged.lef
read_lef /morphcore/experiments/sram22_1k_finish/macro/sram22_256x32m4w8.lef
read_def /trial/soc-pdn.def

set block [ord::get_db_block]
set count 0
set bad 0
foreach inst [$block getInsts] {
  if {[[$inst getMaster] getName] ne "sram22_256x32m4w8"} {continue}
  incr count
  foreach {pin net} {vdd VDD vss VSS} {
    set iterm [$inst findITerm $pin]
    if {$iterm eq "NULL" || [$iterm getNet] eq "NULL" || [[$iterm getNet] getName] ne $net} {
      incr bad
      puts "SRAM_RAIL_FAIL [$inst getName] $pin $net"
    } else {
      puts "SRAM_RAIL_OK [$inst getName] $pin $net"
    }
  }
}
puts "SRAM_RAIL_RESULT instances=$count bad=$bad"
puts "SIGNAL_CONNECTIVITY [design_is_routed -verbose]"
foreach net {VDD VSS} {
  set code [catch {check_power_grid -net $net -error_file /trial/pdn-$net.rpt} result]
  puts "POWER_RESULT $net code=$code value=$result"
  flush stdout
}
write_db /trial/soc-pdn.odb
