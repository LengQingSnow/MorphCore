proc add_targeted_diodes {path block} {
  set master [[ord::get_db] findMaster sky130_fd_sc_hd__diode_2]
  if {$master eq "NULL"} {error "SKY130HD antenna diode is unavailable"}
  set insts {}
  foreach inst [$block getInsts] {
    dict set insts [string map [list "\\" ""] [$inst getName]] $inst
  }

  set fd [open $path r]
  set notes [open /closure/targeted-diode-connections.tsv w]
  set inserted 0
  set clock_count 0
  set split 0
  set stamp [clock seconds]
  while {[gets $fd line] >= 0} {
    lassign [split $line \t] original name count
    set pin [string map [list "\\" ""] $name]
    set slash [string last / $pin]
    set name [string range $pin 0 [expr {$slash - 1}]]
    set port [string range $pin [expr {$slash + 1}] end]
    if {![dict exists $insts $name]} {error "Missing antenna endpoint: $pin"}
    set inst [dict get $insts $name]
    set term [$inst findITerm $port]
    if {$term eq "NULL"} {error "Missing antenna terminal: $pin"}
    set net [$term getNet]
    if {$net eq "NULL" || [$net isSpecial]} {error "Unexpected antenna terminal net: $pin"}
    set net_name [$net getName]
    if {[string map [list "\\" ""] $net_name] ne [string map [list "\\" ""] $original]} {
      incr split
      puts $notes "split\t$original\t$pin\t$net_name"
      continue
    }
    lassign [$term getAvgXY] valid x y
    if {!$valid} {error "Cannot find placed coordinates for antenna endpoint: $pin"}
    if {[[$inst getMaster] getName] eq "sram22_256x32m4w8"} {
      set x [expr {[[$inst getBBox] xMax] + 8000}]
    }
    for {set j 0} {$j < $count} {incr j} {
      set diode [odb::dbInst_create $block $master ECO_DIODE_${stamp}_$inserted]
      if {$diode eq "NULL"} {error "Cannot place diode for $pin"}
      set diode_pin [$diode findITerm DIODE]
      $diode_pin connect $net
      $diode setLocation [expr {$x + 920 * $j}] $y
      $diode setPlacementStatus PLACED
      puts $notes "diode\t$net_name\t$pin\t[$diode getName]\t[$net getSigType]"
      incr inserted
      if {[$net getSigType] eq "CLOCK"} {incr clock_count}
    }
  }
  close $fd
  close $notes
  puts "ECO_MANUAL_DIODE_RESULT inserted=$inserted clock_diodes=$clock_count split_endpoints=$split"
  return $inserted
}
