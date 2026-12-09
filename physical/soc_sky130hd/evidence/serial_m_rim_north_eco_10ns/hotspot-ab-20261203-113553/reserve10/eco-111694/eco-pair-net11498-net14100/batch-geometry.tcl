read_db /out/candidate-upper.odb
set t [ord::get_db_tech]
foreach name {li1 mcon met1 via met2 via2 met3 via3 met4 via4 met5} {
  set l [$t findLayer $name]
  puts "L $name [$l getWidth] [$l getSpacing] [$l getPitch]"
}
foreach v [$t getVias] {
  set name [$v getName]
  foreach box [$v getBoxes] {
    puts "V $name [[$box getTechLayer] getName] [$box xMin] [$box yMin] [$box xMax] [$box yMax]"
  }
}
puts "GEOMETRY_COMPLETE"
