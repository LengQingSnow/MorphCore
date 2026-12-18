read_db $::env(ODB)
set block [ord::get_db_block]
set out [open $::env(OUT) w]
puts $out [join [list TOP [$block getName] [$block getDbUnitsPerMicron]] "\t"]
foreach bt [$block getBTerms] {
  puts $out [join [list PORT [$bt getName] [[$bt getNet] getName]] "\t"]
}
foreach i [$block getInsts] {
  set master [[$i getMaster] getName]
  lassign [$i getOrigin] x y
  puts $out [join [list CELL [$i getName] $master [$i getOrient] $x $y] "\t"]
  foreach pin [$i getITerms] {
    set net [$pin getNet]
    if {$net eq {NULL}} {set netname {}} else {set netname [$net getName]}
    puts $out [join [list PIN [[$pin getMTerm] getName] $netname] "\t"]
  }
}
close $out

