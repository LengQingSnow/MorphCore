# The heavy-load rstb port needs faster edges than a buf_16 can provide.
# Replace the dedicated CTS reset buffer with a non-inverting inverter pair.
set block [ord::get_db_block]
set macro [$block findInst u_mem]
set reset_net [[$macro findITerm rstb] getNet]
set reset_terms [$reset_net getITerms]
if {[llength $reset_terms] != 2 || [llength [$reset_net getBTerms]] != 0} {
  error "Expected a dedicated SRAM reset net at the end of CTS"
}
foreach term $reset_terms {
  if {[[$term getMTerm] getIoType] eq "OUTPUT"} {
    set reset_driver [$term getInst]
  }
}
if {![info exists reset_driver] || [[$reset_driver getMaster] getName] ne "sky130_fd_sc_hd__buf_16"} {
  error "Expected a buf_16 driving the SRAM reset net"
}
set incoming_net [[$reset_driver findITerm A] getNet]
set inverted_net [odb::dbNet_create $block sram_rstb_inverted]
set db [ord::get_db]
set predriver [odb::dbInst_create $block [$db findMaster sky130_fd_sc_hd__clkinv_4] sram_rstb_inv1]
set final_driver [odb::dbInst_create $block [$db findMaster sky130_fd_sc_hd__clkinv_16] sram_rstb_inv2]

odb::dbInst_destroy $reset_driver
[$predriver findITerm A] connect $incoming_net
[$predriver findITerm Y] connect $inverted_net
[$final_driver findITerm A] connect $inverted_net
[$final_driver findITerm Y] connect $reset_net
global_connect

# Site-aligned slots adjacent to the R90 macro reset pin at (339.5, 236.3) um.
place_inst -name sram_rstb_inv1 -location {343.16 236.64} -orientation MX -status FIRM
place_inst -name sram_rstb_inv2 -location {343.16 233.92} -orientation R0 -status FIRM
detailed_placement

# Preserve the last two stages through incremental repair.
set_dont_touch [get_cells {sram_rstb_inv1 sram_rstb_inv2}]
set_dont_touch [get_nets [list [$inverted_net getName] [$reset_net getName]]]
puts "SRAM_RESET_DRIVER clkinv_4 -> clkinv_16 -> u_mem/rstb"
