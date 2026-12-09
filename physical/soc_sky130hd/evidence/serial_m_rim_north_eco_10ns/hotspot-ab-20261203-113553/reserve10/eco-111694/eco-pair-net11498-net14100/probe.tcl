read_db /checkpoint/drt_iter15.odb
set b [ord::get_db_block]
puts "DBU [$b getDbUnitsPerMicron]"
foreach name {net11498 net14100} {
    set n [$b findNet $name]
    puts "NET $name wire=[$n getWire] doNotTouch=[$n isDoNotTouch] guides=[llength [$n getGuides]]"
    foreach p [$n getITerms] {
        lassign [$p getAvgXY] valid x y
        set i [$p getInst]
        puts "TERM $name [$i getName] [[$i getMaster] getName] [[$p getMTerm] getName] [$p getIoType] $x $y"
    }
}
write_def /out/before.def
puts "API [info commands drt::*check*] [info commands odb::*dbWireDecoder*] [info commands odb::*dbWireEncoder*]"
puts "ROUTING [info commands drt::*route*] [info commands design_is_routed]"
if {[llength [info commands drt::check_drc]]} {
    drt::check_drc -box {1249 733 1256 739} -output_file /out/before-box.rpt
}
puts "PROBE_COMPLETE"
