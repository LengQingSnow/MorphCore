foreach cmd {set_global_routing_region_adjustment set_global_routing_layer_adjustment set_nets_to_route set_routing_layers write_guides} {help $cmd}
puts "ODB_GUIDE_DELETE [info commands ::odb::dbGuide_destroy] TCL [info patchlevel]"
