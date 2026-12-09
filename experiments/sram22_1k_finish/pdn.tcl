# Register the macro's lower-case power pins before the platform creates grids.
add_global_connection -net VDD -inst_pattern {^u_mem$} -pin_pattern {^vdd$} -power
add_global_connection -net VSS -inst_pattern {^u_mem$} -pin_pattern {^vss$} -ground

source [file join $::env(PLATFORM_DIR) pdn.tcl]

# The R90 macro exposes vertical met2 rails under the horizontal metal-5 straps.
add_pdn_connect -grid CORE_macro_grid_2 -layers {met2 met5}
