read_db /db/5_1_grt.odb
gui::set_display_controls "*" visible false
gui::set_display_controls "Instances/StdCells/*" visible true
gui::set_display_controls "Instances/Macro" visible true
gui::set_display_controls "Misc/Scale bar" visible true
gui::set_display_controls "Misc/Detailed view" visible true
save_image -resolution 1.25 /evidence/grt-placement.png
gui::set_display_controls "Layers/*" visible true
gui::set_display_controls "Nets/Power" visible true
gui::set_display_controls "Nets/Ground" visible true
gui::set_display_controls "Shape Types/*/*" visible true
save_image -resolution 1.25 /evidence/grt-power-grid.png
