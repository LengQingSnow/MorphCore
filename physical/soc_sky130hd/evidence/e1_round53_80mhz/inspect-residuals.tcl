read_db /result/6_final.odb
set block [ord::get_db_block]
set log [open /proof/parasitic.rpt r]
set traced 0
set connected 0
set not_found 0
while {[gets $log line] >= 0} {
  if {![regexp {^ (.+)/([^/]+)$} $line -> name pin]} {continue}
  incr traced
  set i [$block findInst $name]
  if {$i eq "NULL"} {
    set i [$block findInst [string map {\[ [ \] ]} $name]]
  }
  if {$i eq "NULL"} {
    incr not_found
    puts "UNANNOTATED_PIN_MISSING $name/$pin"
    continue
  }
  set it [$i findITerm $pin]
  if {$it eq "NULL"} {incr not_found; continue}
  set net [$it getNet]
  if {$net eq "NULL"} {continue}
  if {[llength [$net getITerms]] > 1 || [llength [$net getBTerms]] > 0} {
    incr connected
    puts "UNANNOTATED_CONNECTED $name/$pin [$net getName]"
  }
}
close $log
puts "UNANNOTATED_RESULT checked=$traced connected_to_other_port=$connected missing_pin=$not_found"
