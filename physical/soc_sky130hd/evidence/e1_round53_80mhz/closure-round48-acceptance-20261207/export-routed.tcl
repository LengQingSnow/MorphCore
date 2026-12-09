read_db /route/native-final.odb
if {![design_is_routed]} {error "The round 48 routed seed is not connected"}
write_def /verify/routed.def
puts "ROUND48_DEF_EXPORTED"
