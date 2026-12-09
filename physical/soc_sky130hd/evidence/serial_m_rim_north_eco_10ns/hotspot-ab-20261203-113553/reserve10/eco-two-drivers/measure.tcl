set root /morphcore/physical/soc_sky130hd/evidence/serial_m_rim_north_eco_10ns/hotspot-ab-20261203-113553/reserve10
set rf [open $root/hotspot-guides.tcl r]
set original [read $rf]
close $rf
set stop [string first "report_worst_slack -max" $original]
if {$stop < 0} {error "10% baseline measurement boundary missing"}
eval [string range $original 0 [expr {$stop-1}]]
set driver_names {_101881_ _084954_}
proc collect {stage} {
    global driver_names b
    set out /out/$stage
    file mkdir $out
    puts "STAGE $stage"
    report_units
    foreach d $driver_names {
        set i [$b findInst $d]
        set p [$i findITerm Y]
        set n [$p getNet]
        puts "DRIVER $d [[$i getMaster] getName] [$n getName] [$i getLocation]"
        set master [[$i getMaster] getName]
        regsub {_[0-9]+$} $master {_*} pat
        puts "AVAILABLE $d [lmap c [get_lib_cells */$pat] {get_name $c}]"
        if {[catch {report_net -digits 6 [$n getName] > $out/$d.net} why]} {
            puts "REPORT_FALLBACK $why"
            report_net [$n getName] > $out/$d.net
        }
        report_checks -path_delay max -through [get_pins $d/Y] -fields {slew capacitance input_pins} -digits 6 > $out/$d.path
    }
    report_check_types -max_slew -max_capacitance -violators -digits 6 > $out/slew-cap.rpt
    report_worst_slack -max -digits 6
    report_worst_slack -min -digits 6
    report_tns -max -digits 6
    report_tns -min -digits 6
}
collect before
foreach cmd {report_net report_check_types replace_cell detailed_placement global_route read_global_route_segments} {help $cmd}
puts "BASELINE_READY"
if {[file exists /out/change.tcl]} {source /out/change.tcl}
