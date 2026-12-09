read_db /checkpoint/drt_iter15.odb
set b [ord::get_db_block]
set tech [ord::get_db_tech]
proc show_box {tag box} {
    set layer [$box getTechLayer]
    if {$layer eq "NULL"} {return}
    puts "$tag [$layer getName] [$box xMin] [$box yMin] [$box xMax] [$box yMax]"
}
foreach name {_086113_ _086114_} {
    set i [$b findInst $name]
    set m [$i getMaster]
    puts "INST $name [$m getName] [$i getOrient] [$i getLocation] origin=[$i getOrigin]"
    foreach box [$m getObstructions] {show_box "OBS $name" $box}
    foreach it [$i getITerms] {
        set mt [$it getMTerm]
        set n [$it getNet]
        set net [expr {$n eq "NULL" ? "NULL" : [$n getName]}]
        foreach pin [$mt getMPins] {
            foreach box [$pin getGeometry] {show_box "PIN $name [$mt getName] $net" $box}
        }
    }
}
foreach via {L1M1_PR_MR M1M2_PR} {
    puts "VIA $via"
    foreach box [[$tech findVia $via] getBoxes] {show_box "VIA_BOX $via" $box}
}
foreach layer {li1 met1 met2} {
    set l [$tech findLayer $layer]
    puts "RULE $layer width=[$l getWidth] spacing=[$l getSpacing] pitch=[$l getPitch]"
}
puts "PIN_GEOMETRY_COMPLETE"
