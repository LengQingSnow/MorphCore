# SRAM22 uses lowercase rails; standard cells use VPWR/VGND under this platform.
add_global_connection -net VDD -pin_pattern {^vdd$} -power
add_global_connection -net VSS -pin_pattern {^vss$} -ground
source [file join $::env(PLATFORM_DIR) pdn.tcl]
add_pdn_connect -grid CORE_macro_grid_2 -layers {met2 met5}
