read_db /route/routed.odb
if {![design_is_routed]} {error "The integrated route did not connect every signal"}
write_def /verify/routed.def
puts "ROUTED_DEF_EXPORTED"
