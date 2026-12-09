# List constant-driven SRAM signal pins and distance to their actual driver.
read_db $::env(PROFILE_ODB)
set block [ord::get_db_block]
set scale [$block getDbUnitsPerMicron]
puts "macro_pin\tnet\ttie_pin\tother_inputs\tmanhattan_um"
foreach inst [$block getInsts] {
  if {[[$inst getMaster] getName] ne "sram22_256x32m4w8"} {continue}
  foreach port [$inst getITerms] {
    if {[$port getIoType] ne "INPUT"} {continue}
    set net [$port getNet]
    if {$net eq "NULL"} {continue}
    set driver ""
    set inputs 0
    foreach term [$net getITerms] {
      if {[$term getIoType] eq "INPUT"} {incr inputs}
      set src [$term getInst]
      if {[$term getIoType] eq "OUTPUT" && [[$src getMaster] getName] eq "sky130_fd_sc_hd__conb_1"} {set driver $term}
    }
    if {$driver eq ""} {continue}
    lassign [$port getAvgXY] a x1 y1
    lassign [$driver getAvgXY] b x2 y2
    if {!$a || !$b} {error "Missing real pin coordinates"}
    set dist [expr {double(abs($x2 - $x1) + abs($y2 - $y1)) / $scale}]
    puts "[string cat [$inst getName] / [[$port getMTerm] getName]]\t[$net getName]\t[[$driver getInst] getName]/[[$driver getMTerm] getName]\t[expr {$inputs - 1}]\t$dist"
  }
}
