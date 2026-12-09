read_db /db/5_1_grt.odb
set ignored {}
foreach lib [[ord::get_db] getLibs] {
  foreach master [$lib getMasters] {
    if {[regexp {^sky130_fd_sc_hd__(tap|fill|decap)} [$master getName]]} {lappend ignored [$master getName]}
  }
}
puts "PHYSICAL_ONLY_MASTERS $ignored"
write_verilog -remove_cells $ignored /ev/5_1_grt.v
