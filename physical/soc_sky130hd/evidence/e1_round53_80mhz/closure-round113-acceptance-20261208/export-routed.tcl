read_db /verify/round113-drc0.odb
if {![design_is_routed]} {error "The round 113 routed seed is not connected"}
write_def /verify/routed.def
puts "ROUND113_DEF_EXPORTED"
