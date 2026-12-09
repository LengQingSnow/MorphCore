source /drivers/postroute-load.tcl
if {[$block getName] ne "morphcore_soc" || ![design_is_routed]} {error "Invalid or disconnected round-59 seed"}
puts "ROUND59_INPUT_OK"
