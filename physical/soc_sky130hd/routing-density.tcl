# Bin a frozen placement by actual standard-cell area; exclude fixed SRAM macros.
read_db /input/5_1_grt.odb
set b [ord::get_db_block]
set dbu [$b getDbUnitsPerMicron]
set step [expr {100 * $dbu}]
set areas {}
set counts {}
foreach inst [$b getInsts] {
  set m [$inst getMaster]
  if {[string match BLOCK* [$m getType]] || [string match PAD* [$m getType]]} {continue}
  set rect [$inst getBBox]
  set x0 [$rect xMin]; set y0 [$rect yMin]; set x1 [$rect xMax]; set y1 [$rect yMax]
  if {$x1 <= $x0 || $y1 <= $y0} {continue}
  for {set i [expr {$x0 / $step}]} {$i <= ($x1-1)/$step} {incr i} {
    for {set j [expr {$y0 / $step}]} {$j <= ($y1-1)/$step} {incr j} {
      set a [expr {(min($x1,($i+1)*$step)-max($x0,$i*$step))*(min($y1,($j+1)*$step)-max($y0,$j*$step))}]
      dict incr areas "$i,$j" $a
      dict incr counts "$i,$j"
    }
  }
}
set f [open /ev/grt-100um-area.tsv w]
puts $f "x_um\ty_um\toccupied_pct_of_100um_square\tinstances_touching"
dict for {key area} $areas {
  lassign [split $key ,] i j
  puts $f "[expr {$i*100}]\t[expr {$j*100}]\t[format %.3f [expr {100.0*$area/($step*$step)}]]\t[dict get $counts $key]"
}
close $f
foreach n {net14087 net14028 net14133 net12487 net14092} {
  set net [$b findNet $n]
  if {$net eq "NULL"} {continue}
  set drivers {}
  set loads 0
  foreach t [$net getITerms] {
    if {[$t getIoType] eq "OUTPUT"} {
      set inst [$t getInst]
      lappend drivers "[[$inst getMaster] getName]:[$inst getName]/[[$t getMTerm] getName]"
    } else {incr loads}
  }
  puts "HOTSPOT_NET $n loads=$loads driver=$drivers"
}
