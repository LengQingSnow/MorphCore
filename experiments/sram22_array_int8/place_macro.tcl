# R90 aligns the SRAM's met2 power rails to the SKY130HD grid.
source [file join [file dirname [info script]] find_sram.tcl]
set sram_instance [morphcore_sram_instance]
place_inst -name [$sram_instance getName] -location {100 200} -orientation R90 -status FIRM
