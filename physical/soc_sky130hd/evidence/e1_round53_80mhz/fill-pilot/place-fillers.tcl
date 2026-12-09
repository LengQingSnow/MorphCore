read_db /result/6_final.odb
set b [ord::get_db_block]
puts "BEFORE_FILL instances=[llength [$b getInsts]] connectivity=[design_is_routed]"
filler_placement {sky130_fd_sc_hd__fill_1 sky130_fd_sc_hd__fill_2 sky130_fd_sc_hd__fill_4 sky130_fd_sc_hd__fill_8}
global_connect
check_placement -verbose
puts "AFTER_FILL instances=[llength [$b getInsts]] connectivity=[design_is_routed]"
write_def /fill/fill-only.def
write_db /fill/fill-only.odb
