# The stock SKY130HD core grid creates wires but exports no electrical power terminals.
# Put one top-level label and access rectangle wholly on an existing met5 stripe per rail.
set block [ord::get_db_block]
set min_access [ord::microns_to_dbu 1.6]
foreach {rail kind} {VDD POWER VSS GROUND} {
  if {[$block findBTerm $rail] ne "NULL"} {
    set prior [$block findBTerm $rail]
    if {[[$prior getNet] getName] ne $rail || ![llength [$prior getBPins]]} {
      error "Invalid existing $rail terminal"
    }
    continue
  }
  set net [$block findNet $rail]
  if {$net eq "NULL"} { error "Missing supply net $rail" }
  set best "NULL"
  foreach swire [$net getSWires] {
    foreach box [$swire getWires] {
      if {[$box isVia]} {continue}
      if {[[$box getTechLayer] getName] ne "met5"} {continue}
      if {[$box xMax]-[$box xMin] < 2*$min_access || [$box yMax]-[$box yMin] < $min_access} {continue}
      if {$best eq "NULL" || [$box yMax] > [$best yMax]} {set best $box}
    }
  }
  if {$best eq "NULL"} {error "Could not locate a met5 supply stripe on $rail"}
  set term [odb::dbBTerm_create $net $rail]
  $term setIoType INOUT
  $term setSigType $kind
  set pin [odb::dbBPin_create $term]
  $pin setPlacementStatus FIRM
  set x [$best xMin]; set y [$best yMin]
  set rect [odb::dbBox_create $pin [$best getTechLayer] $x $y [expr {$x+$min_access}] [expr {$y+$min_access}]]
  puts "SOC_PG_ACCESS $rail met5 [$rect xMin] [$rect yMin] [$rect xMax] [$rect yMax] dbu"
}
