# Real placed cell rectangles and signal-terminal nets for correlating DRT marker sources.
read_db /input/5_1_grt.odb
set b [ord::get_db_block]
set f [open /ev/grt-signal-cell-boxes.tsv w]
puts $f "inst\tmaster\tx0_dbu\ty0_dbu\tx1_dbu\ty1_dbu\tsignal_nets"
foreach i [$b getInsts] {
  set terms {}
  foreach term [$i getITerms] {
    set net [$term getNet]
    if {$net ne "NULL" && [$net getSigType] ni {POWER GROUND}} {lappend terms [$net getName]}
  }
  if {![llength $terms]} {continue}
  set box [$i getBBox]
  puts $f "[$i getName]\t[[$i getMaster] getName]\t[$box xMin]\t[$box yMin]\t[$box xMax]\t[$box yMax]\t[join $terms { }]"
}
close $f
puts "DBU_PER_UM [$b getDbUnitsPerMicron]"
