# Replay the saved recipe to restore FastRoute's in-memory grid demand.
# An imported segment list reproduces RC but this build printed zero initial demand on incremental routing.
set base_script [readfile $root/hotspot-guides.tcl]
set limit [string first {report_worst_slack -max} $base_script]
if {$limit < 0} {error "Missing base route boundary"}
eval [string range $base_script 0 [expr {$limit-1}]]
set previous [readfile $prior/change.tcl]
set begin [string first {proc target_checks} $previous]
if {$begin < 0} {error "Missing earlier snapshot helper"}
eval [string range $previous 0 [expr {$begin-1}]]
set begin [string first {set orig [save_state $b]} $previous]
set marker {estimate_parasitics -global_routing}
set end [string first $marker $previous $begin]
if {$begin < 0 || $end < 0} {error "Missing earlier cell-change boundary"}
set driver_names {_101881_ _084954_}
set recipe [string range $previous $begin [expr {$end + [string length $marker]-1}]]
eval [string map [list /out/changed-instances.txt /out/replayed-parent-instances.txt] $recipe]
write_global_route_segments /out/replayed.segments
set h1 [lindex [exec sha256sum /out/replayed.segments] 0]
set h2 [lindex [exec sha256sum $prior/segments.txt] 0]
puts "REPLAY_SEGMENTS $h1 parent=$h2"
if {$h1 ne $h2} {error "Replay differs from saved parent segments"}
