# Adjacent single-height rows alternate VPWR and VGND. Preserve left/right mirror.
set dbb [ord::get_db_block]
set rowbands [dict create]
foreach row [$dbb getRows] {
  set box [$row getBBox]
  dict lappend rowbands [$box yMin] [list [$box xMin] [$box xMax] [$box yMax] [$row getOrient] [$row getName]]
}
set mismatches 0
set scanned 0
set repair $::env(FIX_ROW_POLARITY)
foreach inst [$dbb getInsts] {
  set master [$inst getMaster]
  if {[$master getType] eq "BLOCK"} {continue}
  set box [$inst getBBox]
  set y [$box yMin]
  if {![dict exists $rowbands $y]} {continue}
  set x [$box xMin]
  foreach row [dict get $rowbands $y] {
    lassign $row left right high roworient rowname
    if {$x < $left || [$box xMax] > $right || [$box yMax] != $high} {continue}
    incr scanned
    set actual [$inst getOrient]
    if {$actual ni {R0 MY MX R180} || $roworient ni {R0 MY MX R180}} {error "Unknown row or cell orientation"}
    if {($actual in {R0 MY}) != ($roworient in {R0 MY})} {
      set target [dict get {R0 MX MX R0 MY R180 R180 MY} $actual]
      incr mismatches
      puts "ROW_POLARITY [$inst getName] [$master getName] $x $y $rowname row=$roworient cell=$actual corrected=$target"
      if {$repair} {
        $inst setOrient $target
        $inst setLocation $x $y
        set corrected [$inst getBBox]
        if {[$corrected xMin] != $x || [$corrected yMin] != $y} {error "Moved [$inst getName]"}
      }
    }
    break
  }
}
puts "ROW_SCAN scanned=$scanned mismatches=$mismatches apply=$repair"
