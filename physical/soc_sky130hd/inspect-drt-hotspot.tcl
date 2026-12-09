# Sample two recurring met1 shorts and two equal-area diagnostic rectangles.
read_db /input/5_1_grt.odb
set b [ord::get_db_block]
set dbu [$b getDbUnitsPerMicron]
set roots [dict create hot {1000 500 1200 700} control {400 1200 600 1400}]
set samples [list {1157.55 567.27} {1026.95 572.39}]
set fh [open /ev/hotspot-instance-sample.tsv w]
puts $fh "sample\tinstance\tmaster\tx0\ty0\tx1\ty1\tnearby_pins"
set population [dict create]
foreach i [$b getInsts] {
  set master [$i getMaster]; set box [$i getBBox]
  set x0 [expr {double([$box xMin])/$dbu}]; set y0 [expr {double([$box yMin])/$dbu}]
  set x1 [expr {double([$box xMax])/$dbu}]; set y1 [expr {double([$box yMax])/$dbu}]
  set x [expr {($x0+$x1)/2.0}]; set y [expr {($y0+$y1)/2.0}]
  set name [$master getName]
  dict for {key rect} $roots {
    lassign $rect l bot r top
    if {$x >= $l && $x < $r && $y >= $bot && $y < $top} {
      dict incr population [list $key $name]
    }
  }
  foreach q $samples {
    lassign $q xx yy
    if {$xx < $x0-2.0 || $xx > $x1+2.0 || $yy < $y0-2.0 || $yy > $y1+2.0} {continue}
    set pins {}
    foreach t [$i getITerms] {
      set nt [$t getNet]
      if {$nt ne "NULL" && [$nt getSigType] ni {POWER GROUND}} {
        lappend pins "[[$t getMTerm] getName]=[$nt getName]"
      }
    }
    puts $fh "$q\t[$i getName]\t$name\t$x0\t$y0\t$x1\t$y1\t[join $pins ,]"
  }
}
close $fh
set f [open /ev/hotspot-master-counts.tsv w]
puts $f "rectangle\tmaster\tinstances_by_center"
dict for {key val} $population { lassign $key rect name; puts $f "$rect\t$name\t$val" }
close $f
