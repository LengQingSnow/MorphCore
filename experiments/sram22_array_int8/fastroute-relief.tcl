# Leave more detailed-routing room on the local pin-access layers.
set_global_routing_layer_adjustment met1-met2 0.38
set_global_routing_layer_adjustment met3-met5 0.13
set_routing_layers -clock $::env(MIN_CLK_ROUTING_LAYER)-$::env(MAX_ROUTING_LAYER)
set_routing_layers -signal $::env(MIN_ROUTING_LAYER)-$::env(MAX_ROUTING_LAYER)
