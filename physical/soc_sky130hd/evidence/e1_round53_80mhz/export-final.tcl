read_db /result/6_final.odb
set block [ord::get_db_block]
if {[$block getName] ne "morphcore_soc" || ![design_is_routed]} {error "Unexpected or unrouted input"}
set ignore {}
set p_idx 0
foreach lib [[ord::get_db] getLibs] {
  foreach master [$lib getMasters] {
    if {[regexp {^sky130_fd_sc_hd__(tap|fill|decap)} [$master getName]]} {lappend ignore [$master getName]}
  }
}
puts "FINAL_INSTANCES [llength [$block getInsts]]"
puts "FINAL_NETS [llength [$block getNets]]"
write_def /result/6_final.def
write_verilog -remove_cells $ignore /result/6_final.v
puts "FINAL_EXPORT_DONE"
