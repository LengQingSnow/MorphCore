source /morphcore/physical/soc_sky130hd/hotspot-guides.tcl
if {[llength [info commands write_global_route_segments]]} {
  write_global_route_segments /out/segments.txt
}
puts "GRID_API [lsort [info commands ::odb::dbGCellGrid_*]]"
set gc [$b getGCellGrid]
if {$gc ne "NULL"} {
  if {[catch {
    set xs [$gc getGridX]
    set ys [$gc getGridY]
    set f [open /out/hotspot-grid.tsv w]
    puts $f "layer\tx_dbu\ty_dbu\tusage\tcapacity"
    set dbu [$b getDbUnitsPerMicron]
    set tech [ord::get_db_tech]
    foreach layer {met1 met2 met3 met4 met5} {
      set ly [$tech findLayer $layer]
      for {set i 0} {$i < [llength $xs]} {incr i} {
        set x [lindex $xs $i]
        if {$x < 1000*$dbu || $x >= 1200*$dbu} {continue}
        for {set j 0} {$j < [llength $ys]} {incr j} {
          set y [lindex $ys $j]
          if {$y < 500*$dbu || $y >= 700*$dbu} {continue}
          puts $f "$layer\t$x\t$y\t[$gc getUsage $ly $i $j]\t[$gc getCapacity $ly $i $j]"
        }
      }
    }
    close $f
    puts "GRID_WRITTEN $dbu"
  } why]} {puts "GRID_OPTIONAL_INFO $why"}
}
puts "AB_MEASUREMENTS_FINISHED"
