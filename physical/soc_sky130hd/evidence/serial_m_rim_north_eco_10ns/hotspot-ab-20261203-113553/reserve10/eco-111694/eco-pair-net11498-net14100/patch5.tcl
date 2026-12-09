read_db /checkpoint/drt_iter15.odb
set b [ord::get_db_block]
set tech [ord::get_db_tech]
proc add_via {tech block enc name} {
    set via [$tech findVia $name]
    if {$via ne "NULL"} {
        $enc addTechVia $via
    } else {
        set via [$block findVia $name]
        if {$via eq "NULL"} {error "Missing via $name"}
        $enc addVia $via
    }
}
set encoder [odb::dbWireEncoder]
foreach net {net11498 net11538 net14100} {
    set wire [[$b findNet $net] getWire]
    if {$wire eq "NULL"} {error "Missing original wire $net"}
    $encoder begin $wire
    source /out/encode-${net}-v5.tcl
    $encoder end
}
puts "ROUTED [design_is_routed]"
drt::check_drc -box {1249000 733000 1256000 739000} -output_file /out/after-v5.rpt
write_def /out/after-v5.def
write_db /out/candidate-v5.odb
puts "PATCH_TRIAL_COMPLETE"
