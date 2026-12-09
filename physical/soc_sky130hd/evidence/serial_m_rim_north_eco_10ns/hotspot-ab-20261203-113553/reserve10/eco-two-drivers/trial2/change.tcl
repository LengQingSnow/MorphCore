proc save_state {block} {
    set s [dict create]
    foreach i [$block getInsts] {dict set s [$i getName] [list [[$i getMaster] getName] [$i getOrient] [$i getLocation]]}
    return $s
}
proc target_checks {stage} {
    foreach net {_047259_ _032020_} {
        report_check_types -net [get_nets $net] -max_slew -max_capacitance -max_count 16 -digits 6 > /out/$stage/$net.limits
    }
}
target_checks before
set orig [save_state $b]
global_route -start_incremental
foreach {name old new} {_101881_ 1 2 _084954_ 2 4} {
    set i [$b findInst $name]
    if {[[$i getMaster] getName] ne "sky130_fd_sc_hd__nor2_$old"} {error "Unexpected master at $name"}
    replace_cell $name sky130_fd_sc_hd__nor2_$new
    if {[[$i getMaster] getName] ne "sky130_fd_sc_hd__nor2_$new"} {error "Replacement failed at $name"}
}
# Find the nearest unoccupied site around the original cell. Preserve every other instance.
proc place_on_free_site {block inst original} {
    lassign $original master orient loc
    lassign $loc ox oy
    set bbox [$inst getBBox]
    set width [expr {[$bbox xMax]-[$bbox xMin]}]
    set height [expr {[$bbox yMax]-[$bbox yMin]}]
    set radius 80000
    set boxes {}
    foreach obj [concat [$block getInsts] [$block getBlockages]] {
        if {$obj eq $inst} {continue}
        set box [$obj getBBox]
        set lx [$box xMin]; set ly [$box yMin]; set ux [$box xMax]; set uy [$box yMax]
        if {$ux > $ox-$radius && $lx < $ox+$radius+$width && $uy > $oy-$radius && $ly < $oy+$radius+$height} {
            lappend boxes [list $lx $ly $ux $uy]
        }
    }
    set best_dist [expr {$radius+1}]
    set best {}
    foreach row [$block getRows] {
        set r [$row getBBox]
        set y [$r yMin]
        set dy [expr {abs($y-$oy)}]
        if {$dy > $radius || [$r yMax]-$y != $height} {continue}
        set origin [$r xMin]
        set site [[$row getSite] getWidth]
        set left [expr {int(ceil(double(max($origin,$ox-$radius)-$origin)/$site))}]
        set last [expr {min([$r xMax]-$width,$ox+$radius)}]
        set intervals {}
        foreach rect $boxes {
            lassign $rect lx ly ux uy
            if {$y < $uy && $y+$height > $ly} {lappend intervals [list $lx $ux]}
        }
        for {set x [expr {$origin+$left*$site}]} {$x <= $last} {incr x $site} {
            set dist [expr {abs($x-$ox)+$dy}]
            if {$dist >= $best_dist} {continue}
            set clear 1
            foreach range $intervals {
                lassign $range lx ux
                if {$x < $ux && $x+$width > $lx} {set clear 0; break}
            }
            if {!$clear} {continue}
            set target $orient
            if {($orient in {R0 MY}) != ([$row getOrient] in {R0 MY})} {
                set target [dict get {R0 MX MX R0 MY R180 R180 MY} $orient]
            }
            set best [list $x $y $target]
            set best_dist $dist
        }
    }
    if {$best eq {}} {error "No free legal site within 80 um of [$inst getName]"}
    lassign $best x y orient
    $inst setOrient $orient
    $inst setLocation $x $y
    puts "LOCAL_SITE [$inst getName] from=$loc to=$x,$y orient=$orient dbu_distance=$best_dist"
}
foreach n $driver_names {
    place_on_free_site $b [$b findInst $n] [dict get $orig $n]
}

set ::env(FIX_ROW_POLARITY) 0
source /morphcore/physical/soc_sky130hd/align-row-power.tcl
if {$mismatches} {error "Row polarity mismatch after legalization"}
check_placement -verbose
set now [save_state $b]
if {[dict size $orig] != [dict size $now]} {error "Unexpected addition/removal of instances"}
set fp [open /out/changed-instances.txt w]
set edits 0
dict for {name prev} $orig {
    set post [dict get $now $name]
    if {$prev ne $post} {
        puts $fp "$name $prev -> $post"
        incr edits
    }
    if {[lindex $prev 0] ne [lindex $post 0] && $name ni {_101881_ _084954_}} {error "Unexpected resized cell $name"}
}
close $fp
if {$edits != 2} {error "Expected exactly two altered instances; found $edits"}
puts "INSTANCE_DIFF $edits"
global_route -end_incremental -congestion_iterations 120 -congestion_report_file /out/congestion-eco.rpt -verbose
estimate_parasitics -global_routing
collect after
target_checks after
report_checks -path_delay max -digits 6 > /out/after/worst-setup.rpt
report_checks -path_delay min -digits 6 > /out/after/worst-hold.rpt
write_global_route_segments /out/segments.txt
write_guides /out/route.guide
write_db /out/guides.odb
set debugfile [open [file join [file dirname $root] measure.tcl] r]
set grid_script [read $debugfile]
close $debugfile
set pos [string first {set gc [$b getGCellGrid]} $grid_script]
if {$pos < 0} {error "Missing grid export"}
eval [string range $grid_script $pos end]
puts "LOCAL_ECO_COMPLETE"
