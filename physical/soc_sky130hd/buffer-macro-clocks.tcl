# One equivalent clock buffer per large SRAM input, after default clock-tree construction.
# Its Liberty clock pin is 0.221811 pF and its transition limit is 0.351 ns.
set block [ord::get_db_block]
set dbu [$block getDbUnitsPerMicron]
set by_name [dict create]
foreach cell [get_cells -hierarchical -filter {ref_name == sram22_256x32m4w8}] {
  set clean [string map [list "\\" ""] [get_full_name $cell]]
  set pin [get_pins -of_objects $cell -filter {name == clk}]
  if {[llength $pin] != 1} {error "Expected one CLK on $clean, got $pin"}
  dict set by_name $clean $pin
}
if {[dict size $by_name] != 13} {error "Expected 13 SRAM clock endpoints; got [dict size $by_name]"}
set n 0
foreach inst [$block getInsts] {
  if {[[$inst getMaster] getName] ne "sram22_256x32m4w8"} {continue}
  set clean [string map [list "\\" ""] [$inst getName]]
  set pin [dict get $by_name $clean]
  set bbox [$inst getBBox]
  if {[$inst getOrient] ne "R90"} {error "Macro clock pin faces unexpected edge on $clean"}
  # Adopt the actual transformed pin ordinate. With R90 the access point
  # sits on the east edge. Aim into legal standard-cell rows outside its halo.
  lassign [[$inst findITerm clk] getAvgXY] have_xy px py
  if {!$have_xy} {error "Cannot locate $clean/clk"}
  set location [list [expr {double([$bbox xMax]) / $dbu + 9.0}] [expr {double($py) / $dbu}]]
  set name SRAM_CLK_LEAF_$n
  set original [[$inst findITerm clk] getNet]
  set result [insert_buffer -buffer_cell sky130_fd_sc_hd__clkbuf_16 -load_pins $pin -location $location -buffer_name $name -net_name ${name}_OUT]
  set load [[$inst findITerm clk] getNet]
  set pins {}
  foreach t [$load getITerms] {lappend pins [list [[$t getInst] getName] [[$t getMTerm] getName]]}
  puts "SOC_MACRO_CLOCK $clean old=[$original getName] new=[$load getName] terms=$pins initial_location=$location result=$result"
  if {$load eq $original || [llength $pins] != 2} {error "Local clock buffer insertion failed on $clean"}
  incr n
}
if {$n != 13} {error "Expected thirteen inserted leaves, saw $n"}
global_connect
