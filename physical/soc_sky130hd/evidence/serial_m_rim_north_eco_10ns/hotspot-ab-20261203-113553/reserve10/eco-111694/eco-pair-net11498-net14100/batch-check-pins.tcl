read_db /out/candidate-upper.odb
set block [ord::get_db_block]
foreach name {_033166_ net11167} {
    set net [$block findNet $name]
    foreach it [$net getITerms] {
        set inst [$it getInst]
        set term [$it getMTerm]
        lassign [$inst getOrigin] x y
        foreach p [$term getMPins] {
            foreach box [$p getGeometry] {
                set layer [$box getTechLayer]
                if {$layer eq "NULL" || [$layer getName] ne "li1"} {continue}
                puts "PIN $name [$inst getName]/[$term getName] [$inst getOrient] $x $y [$box xMin] [$box yMin] [$box xMax] [$box yMax]"
            }
        }
    }
}
puts "BATCH_PIN_GEOMETRY_COMPLETE"
