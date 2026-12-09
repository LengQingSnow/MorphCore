read_db /proof/antenna-pilot/antenna-edit-unverified.odb
set b [ord::get_db_block]
set f [open /proof/antenna-pilot/multi-terminal-without-wire.tsv w]
set missing 0
foreach n [$b getNets] {
  if {[$n getSigType] in {POWER GROUND}} {continue}
  set ports [expr {[llength [$n getITerms]] + [llength [$n getBTerms]]}]
  if {$ports < 2 || [$n getWire] ne "NULL"} {continue}
  incr missing
  puts $f "[$n getName]\t$ports"
}
close $f
puts "PILOT_MULTI_TERMINAL_NO_WIRE $missing"
