set base /out/guided-a-20261204
read_db ${base}/narrow-a-final.odb
if {![design_is_routed]} {error "Pilot has unrouted nets"}
write_def /tmp/narrow-pilot.def
exec python3 /out/guided-pilot-continuity.py /tmp/narrow-pilot.def $base/narrow-a-connectivity.json
puts "NARROW_PILOT_CONNECTIVITY_PASS"
