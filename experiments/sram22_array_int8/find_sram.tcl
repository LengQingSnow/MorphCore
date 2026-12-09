# Use the hard macro's master name so flattened wrapper names can change.
proc morphcore_sram_instance {} {
  set macros {}
  foreach inst [[ord::get_db_block] getInsts] {
    if {[[$inst getMaster] getName] eq {sram22_256x32m4w8}} {
      lappend macros $inst
    }
  }
  if {[llength $macros] != 1} {
    error "Expected one SRAM22 hard macro, found [llength $macros]"
  }
  return [lindex $macros 0]
}
