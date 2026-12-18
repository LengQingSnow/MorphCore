# Electrical violation grouping, accounting for duplicate pins on a net.
# Load a placed DB and run reports before calling.
proc map_violations {name order} {
set block [ord::get_db_block]
set instances {}
foreach inst [$block getInsts] {
  set iname [string map [list "\\" ""] [$inst getName]]
  dict set instances $iname $inst
}
set fd [open ./$name-annotation.rpt r]
set audit [open ./$name-unannotated.tsv w]
puts $audit "pin\tmaster\tnet\tloads"
set unmapped 0
set known -1
set partial -1
set live 0
while {[gets $fd line]>=0} {
  set line [string trim $line]
  if {[regexp {^Found ([0-9]+) unannotated drivers\.} $line -> num]} {set known $num;continue}
  if {[regexp {^Found ([0-9]+) partially unannotated drivers\.} $line -> num]} {set partial $num;continue}
  if {$line eq {}} {continue}
  set slash [string last / $line]
  if {$slash<0} {error "Unknown unannotated port $line"}
  set inst [dict get $instances [string map [list "\\" ""] [string range $line 0 [expr {$slash-1}]]]]
  set iterm [$inst findITerm [string range $line [expr {$slash+1}] end]]
  if {$iterm eq "NULL" || [$iterm getIoType] ne "OUTPUT"} {error "Unknown unannotated pin $line"}
  set wire [$iterm getNet]
  set count 0
  set netname -
  if {$wire ne "NULL"} {
    set netname [$wire getName]
    set count [expr {[llength [$wire getITerms]]+[llength [$wire getBTerms]]-1}]
  }
  if {$count>0} {incr live}
  puts $audit "$line\t[[$inst getMaster] getName]\t$netname\t$count"
  incr unmapped
}
close $audit
close $fd
puts "ANNOTATION_AUDIT reported=$known checked=$unmapped partial=$partial connected_unannotated=$live"
if {$known!=$unmapped || $live!=0 || $partial!=0} {error "SPEF coverage requires review"}
foreach c $order {
set report [open ./$name-$c-electrical.rpt r]
set dst [open ./$name-$c-map.tsv w]
puts $dst "TYPE\tPIN\tNET\tNET_TYPE\tDRIVERS\tLOADS\tLIMIT\tMEASURED\tSLACK"
set kind {}
while {[gets $report line] >= 0} {
  set line [string trim $line]
  if {$line in {"max slew" "max capacitance"}} {set kind $line; continue}
  if {![regexp {^(\S+)\s+(\S+)\s+(\S+)\s+(\S+)\s+\(VIOLATED\)$} $line -> pin limit measured slack]} {continue}
  set slash [string last / $pin]
  set instance [string map [list "\\" ""] [string range $pin 0 [expr {$slash - 1}]]]
  set terminal [string range $pin [expr {$slash + 1}] end]
  if {$slash < 0} {
    set bterm [$block findBTerm $terminal]
    if {$bterm eq "NULL"} {error "Unknown violating port $pin"}
    set net [$bterm getNet]
  } else {
    set iterm [[dict get $instances $instance] findITerm $terminal]
    if {$iterm eq "NULL"} {error "Unknown violating pin $pin"}
    set net [$iterm getNet]
  }
  if {$net eq "NULL"} {error "Missing electrical net for $pin"}
  set drivers {}
  set loads 0
  foreach iterm [$net getITerms] {
    if {[$iterm getIoType] eq "OUTPUT"} {
      set inst [$iterm getInst]
      lappend drivers "[$inst getName]/[[$iterm getMTerm] getName]([[$inst getMaster] getName])"
    } else {incr loads}
  }
  foreach bterm [$net getBTerms] {
    if {[$bterm getIoType] eq "INPUT"} {
      lappend drivers "[$bterm getName](port)"
    } else {incr loads}
  }
  puts $dst "$kind\t$pin\t[$net getName]\t[$net getSigType]\t[join $drivers {, }]\t$loads\t$limit\t$measured\t$slack"
}
close $report
close $dst
}
}
