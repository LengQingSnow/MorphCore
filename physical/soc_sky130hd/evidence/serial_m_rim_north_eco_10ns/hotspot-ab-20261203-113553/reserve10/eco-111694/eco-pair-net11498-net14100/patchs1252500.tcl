read_db /out/candidate-v2.odb
set b [ord::get_db_block]
set tech [ord::get_db_tech]
set target [$b findNet net11538]
set wire [$target getWire]
if {$wire eq "NULL"} {error "Missing original wire"}
set pins [llength [$target getITerms]]
set guides [llength [$target getGuides]]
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
$encoder begin $wire
source /out/encode-net11538-s1252500.tcl
$encoder end
puts "PATCH_WIRE_WRITTEN $pins pins $guides guides"
write_db /out/candidate-s1252500.odb
drt::check_drc -box {1249000 733000 1256000 739000} -output_file /out/after-s1252500.rpt
