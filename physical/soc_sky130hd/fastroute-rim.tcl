# A fixed macro reduces real routing capacity via its LEF OBS and the PDN.
# Restore reserved headroom only. No metal obstacles, vias or spacing rules change.
set_global_routing_layer_adjustment met1-met5 0.0
set_routing_layers -clock $::env(MIN_CLK_ROUTING_LAYER)-$::env(MAX_ROUTING_LAYER)
set_routing_layers -signal $::env(MIN_ROUTING_LAYER)-$::env(MAX_ROUTING_LAYER)
