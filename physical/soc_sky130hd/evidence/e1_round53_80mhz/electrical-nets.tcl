read_db /result/6_final.odb
set b [ord::get_db_block]
set h [open /proof/slew-cap-violators.rpt r]
set f [open /proof/electrical-nets.tsv w]
puts $f "kind\tpin\tnet\tsignal_type\tloads\tslack"
set kind ""
set canonical {}
foreach inst [$b getInsts] {
  set name [regsub -all {\\} [$inst getName] ""]
  dict set canonical $name $inst
}
while {[gets $h line]>=0} {
  if {[regexp {^max (slew|capacitance)} $line -> k]} {set kind $k}
  if {![regexp {^\s*(\S+)\s+[-\d.]+\s+[-\d.]+\s+([-\d.]+) \(VIOLATED\)} $line -> target slack]} {continue}
  if {![regexp {^(.+)/([^/]+)$} $target -> name pin]} {continue}
  set inst "NULL"
  if {[dict exists $canonical $name]} {set inst [dict get $canonical $name]}
  if {$inst eq "NULL"} {puts $f "$kind\t$target\tNO_INSTANCE\t-\t-\t$slack"; continue}
  set ip [$inst findITerm $pin]
  if {$ip eq "NULL"} {
    foreach term [$inst getITerms] {
      set mterm [$term getMTerm]
      if {[regsub -all {\\} [$mterm getName] ""] eq $pin} {set ip $term; break}
    }
  }
  if {$ip eq "NULL" || [$ip getNet] eq "NULL"} {puts $f "$kind\t$target\tNO_NET\t-\t-\t$slack"; continue}
  set net [$ip getNet]
  set loads 0
  foreach i [$net getITerms] {if {[$i getIoType] eq "INPUT"} {incr loads}}
  puts $f "$kind\t$target\t[$net getName]\t[$net getSigType]\t$loads\t$slack"
}
close $h
close $f
