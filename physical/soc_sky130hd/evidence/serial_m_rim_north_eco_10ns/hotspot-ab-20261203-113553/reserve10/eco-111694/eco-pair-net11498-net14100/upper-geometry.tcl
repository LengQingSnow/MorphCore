read_db /checkpoint/drt_iter15.odb
set t [ord::get_db_tech]
foreach name {met1 met2 met3 met4 met5} {
    set l [$t findLayer $name]
    puts "L $name [$l getWidth] [$l getSpacing] [$l getPitch]"
}
foreach v [$t getVias] {
    set name [$v getName]
    if {![regexp {^(M[1-4]M[2-5])_PR$} $name]} {continue}
    foreach box [$v getBoxes] {
        puts "V $name [[$box getTechLayer] getName] [$box xMin] [$box yMin] [$box xMax] [$box yMax]"
    }
}
puts "GEOMETRY_COMPLETE"
