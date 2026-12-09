set label $::env(BATCH_CASE)
if {[info exists ::env(BATCH_INPUT)]} {
    read_db /out/$::env(BATCH_INPUT)
} else {
    read_db /out/candidate-upper.odb
}
set block [ord::get_db_block]
set tech [ord::get_db_tech]
set encoder [odb::dbWireEncoder]
proc add_via {tech block encoder name} {
    set via [$tech findVia $name]
    if {$via ne "NULL"} {$encoder addTechVia $via; return}
    set via [$block findVia $name]
    if {$via eq "NULL"} {error "Missing via $name"}
    $encoder addVia $via
}
foreach patch $::env(BATCH_SCRIPTS) {
    if {![regexp {^(?:graft|manual)-.*-([^ -]+)\.tcl$} $patch _ name]} {error "Invalid patch $patch"}
    set net [$block findNet $name]
    if {$net eq "NULL"} {error "Missing net $name"}
    set wire [$net getWire]
    if {$wire eq "NULL"} {error "Missing wire $name"}
    $encoder begin $wire
    source /out/$patch
    $encoder end
    puts "ROUTE_WRITTEN $name"
}
if {![design_is_routed]} {error "Unrouted design"}
if {$::env(BATCH_SIDE) eq "A"} {
    set bounds {1230000 716000 1274100 737000}
    set focus {1244800 721400 1249400 723100}
} elseif {$::env(BATCH_SIDE) eq "B"} {
    set bounds {1236000 704000 1257900 721100}
    set focus {1246000 708000 1249000 710000}
} else {error "Invalid batch window"}
drt::check_drc -box $bounds -output_file /out/trial-$label-area.rpt
drt::check_drc -box $focus -output_file /out/trial-$label-focus.rpt
if {[info exists ::env(BATCH_SAVE)] && $::env(BATCH_SAVE) eq "yes"} {
    write_def /out/trial-$label.def
    write_db /out/trial-$label.odb
}
puts "BATCH_TRIAL_COMPLETE $label"
