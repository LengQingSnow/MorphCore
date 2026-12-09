# Use placed SRAM pin coordinates to keep the final buffer-to-pin segment short.
proc repair_sram_slew {path block} {
  set failing [dict create]
  set fd [open $path r]
  set slew_section 0
  while {[gets $fd line] >= 0} {
    if {[string trim $line] eq "max slew"} {set slew_section 1}
    if {[string trim $line] eq "max capacitance"} {break}
    if {$slew_section && [regexp {^\s*(\S+\.u_mem)/(\S+)\s+.+\(VIOLATED\)} $line -> inst pin]} {
      dict lappend failing $inst $pin
    }
  }
  close $fd
  if {![dict size $failing]} {return 0}
  set dbu [$block getDbUnitsPerMicron]
  set cells {}
  foreach cell [get_cells -hierarchical -filter {ref_name == sram22_256x32m4w8}] {
    dict set cells [string map [list "\\" ""] [get_full_name $cell]] $cell
  }
  set repaired 0
  foreach inst [$block getInsts] {
    set name [string map [list "\\" ""] [$inst getName]]
    if {![dict exists $failing $name]} {continue}
    if {[$inst getOrient] ne "R90"} {error "Unexpected SRAM orientation for $name"}
    set pins {}
    foreach pin [get_pins -of_objects [dict get $cells $name]] {
      dict set pins [get_name $pin] $pin
    }
    foreach port [dict get $failing $name] {
      if {![dict exists $pins $port]} {error "SRAM pin missing: $name/$port"}
      set term [$inst findITerm $port]
      lassign [$term getAvgXY] valid xx yy
      if {!$valid} {error "SRAM pin coordinate missing: $name/$port"}
      set loc [list [expr {double([[$inst getBBox] xMax]) / $dbu + 8.0}] [expr {double($yy) / $dbu}]]
      set target [dict get $pins $port]
      set serial [clock seconds]_$repaired
      set flags [list -buffer_cell sky130_fd_sc_hd__buf_8 -location $loc \
        -buffer_name ECO_SRAM_BUF_$serial -net_name ECO_SRAM_NET_$serial]
      if {[$term getIoType] eq "INPUT"} {
        insert_buffer {*}$flags -load_pins $target
      } elseif {[$term getIoType] eq "OUTPUT"} {
        insert_buffer {*}$flags -net [get_nets -of_objects $target]
      } else {
        error "Unexpected SRAM port direction: $name/$port"
      }
      puts "ECO_SRAM_BUFFER $name/$port target=$loc"
      incr repaired
    }
    dict unset failing $name
  }
  if {[dict size $failing]} {error "Unmatched SRAM instances: [dict keys $failing]"}
  return $repaired
}
