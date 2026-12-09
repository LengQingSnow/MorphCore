source [file join [file dirname [info script]] find_sram.tcl]
set sram_instance [morphcore_sram_instance]
set sram_pattern [format {^%s$} [string map {. {[.]}} [$sram_instance getName]]]
add_global_connection -net VDD -inst_pattern $sram_pattern -pin_pattern {^vdd$} -power
add_global_connection -net VSS -inst_pattern $sram_pattern -pin_pattern {^vss$} -ground
source [file join $::env(PLATFORM_DIR) pdn.tcl]
add_pdn_connect -grid CORE_macro_grid_2 -layers {met2 met5}
