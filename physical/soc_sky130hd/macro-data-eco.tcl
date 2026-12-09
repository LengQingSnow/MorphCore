# Start with the archived, timing-clean CTS. Give the large rstb pin a local
# two-inverter driver. The first inverter restores the original polarity
# together with the second. The two physical nets are individually checked.
source /morphcore/physical/soc_sky130hd/add_pg_ports.tcl
set b [ord::get_db_block]
set db [ord::get_db]
set dbu [$b getDbUnitsPerMicron]
set inv4 [$db findMaster sky130_fd_sc_hd__clkinv_4]
set inv16 [$db findMaster sky130_fd_sc_hd__clkinv_16]
if {$inv4 eq "NULL" || $inv16 eq "NULL"} {error "Missing clock-inverter cell for reset ECO"}
set data_cells [dict create]
foreach c [get_cells -hierarchical -filter {ref_name == sram22_256x32m4w8}] {
  set key [string map [list "\\" ""] [get_full_name $c]]
  dict set data_cells $key $c
}
set nr 0; set nd 0
foreach i [$b getInsts] {
  if {[[$i getMaster] getName] ne "sram22_256x32m4w8"} {continue}
  set name [string map [list "\\" ""] [$i getName]]
  if {[$i getOrient] ne "R90"} {error "Unexpected orientation $name"}
  set bbox [$i getBBox]
  set x [expr {double([$bbox xMax]) / $dbu + 8.0}]
  set rst [$i findITerm rstb]; lassign [$rst getAvgXY] valid px py
  if {!$valid} {error "Unknown rstb geometry for $name"}
  set y [expr {double($py) / $dbu}]
  set old [$rst getNet]
  set a [odb::dbInst_create $b $inv4 SRAM_RST_PRE_$nr]
  set z [odb::dbInst_create $b $inv16 SRAM_RST_LAST_$nr]
  set middle [odb::dbNet_create $b SRAM_RST_INV_$nr]
  set last [odb::dbNet_create $b SRAM_RST_OUT_$nr]
  [$a findITerm A] connect $old
  [$a findITerm Y] connect $middle
  [$z findITerm A] connect $middle
  [$z findITerm Y] connect $last
  $rst disconnect
  $rst connect $last
  place_inst -name [$a getName] -location [list $x [expr {$y+6.0}]] -orientation R0 -status PLACED
  place_inst -name [$z getName] -location [list $x $y] -orientation R0 -status PLACED
  if {[llength [$middle getITerms]] != 2 || [llength [$last getITerms]] != 2} {error "Invalid reset chain at $name"}
  puts "SOC_MACRO_RST $name [$old getName] -> [$a getName]/Y -> [$z getName]/Y -> rstb"
  incr nr
  # Only these five SRAM data pins violated after the unmodified global route.
  set bits {}
  if {$name in {{memory.g_bank[9].u_mem} {memory.g_bank[10].u_mem}}} {set bits {22 30}}
  if {$name eq {memory.g_bank[8].u_mem}} {set bits {22}}
  foreach bit $bits {
    set mterm [format {din[%d]} $bit]
    set pin {}
    foreach candidate [get_pins -of_objects [dict get $data_cells $name]] {
      if {[get_name $candidate] eq $mterm} {set pin $candidate; break}
    }
    if {$pin eq {}} {error "Missing $name/$mterm"}
    set it [$i findITerm $mterm]; lassign [$it getAvgXY] located xx yy
    if {!$located} {error "Unknown geometry on $mterm"}
    set loc [list $x [expr {double($yy)/$dbu}]]
    insert_buffer -buffer_cell sky130_fd_sc_hd__buf_8 -load_pins $pin -location $loc -buffer_name SRAM_DATA_BUF_$nd -net_name SRAM_DATA_OUT_$nd
    if {[llength [[$it getNet] getITerms]] != 2} {error "Bad local data buffer on $name/$mterm"}
    incr nd
  }
}
if {$nr != 13 || $nd != 5} {error "Expected 13 reset pairs and 5 data buffers; got $nr and $nd"}
global_connect
detailed_placement
check_placement -verbose
puts "SOC_MACRO_DATA_ECO reset_pairs=$nr data_buffers=$nd"
