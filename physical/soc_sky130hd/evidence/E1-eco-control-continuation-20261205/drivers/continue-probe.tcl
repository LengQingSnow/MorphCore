read_db /out/input/round-1.odb
puts "DRT_COMMANDS [lsort [info commands drt::*]]"
set b [ord::get_db_block]
foreach method {getMarkerCategories getMarkerCategory} {
  if {![catch {$b $method} value]} {
    puts "BLOCK_MARKER_METHOD $method $value"
    if {$method eq "getMarkerCategories"} {
      foreach cat $value {
        puts "MARKER_CATEGORY [$cat getName]"
        foreach cm {getMarkers getMarkerCategories getAllMarkers} {
          if {![catch {$cat $cm} items]} {puts "MARKER_CATEGORY_METHOD $cm [llength $items]"}
        }
      }
    }
  }
}
puts "ENGINE_PROBE_DONE"
