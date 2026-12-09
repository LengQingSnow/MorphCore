# Retain the reset buffer placement used by the single-buffer reference.
set experiment [file dirname [info script]]
source [file join $experiment place_sram_reset.tcl]

set block [ord::get_db_block]
set macro [morphcore_sram_instance]
if {[$macro getOrient] ne "R90" || [$macro getLocation] ne "100000 200000" ||
    [$block getDbUnitsPerMicron] != 1000} {
  error "Unexpected SRAM macro placement or database scale"
}

# Bits 0-2 address the two data banks. Bits 3-7 are local constant-zero loads.
# These rows and the x coordinate match the legal site grid at the macro edge.
foreach {bit y orientation} {3 353.60 R0 4 348.16 R0 5 340.00 MX 6 334.56 MX 7 329.12 MX} {
  set macro_pin [$macro findITerm [format {addr[%d]} $bit]]
  set net [$macro_pin getNet]
  if {$net eq "NULL" || [llength [$net getITerms]] != 2 ||
      [llength [$net getBTerms]] != 0} {
    error "Expected one dedicated tie driver for SRAM addr\[$bit\]"
  }
  set tie {}
  foreach pin [$net getITerms] {
    if {$pin eq $macro_pin} { continue }
    set inst [$pin getInst]
    if {[[$inst getMaster] getName] eq "sky130_fd_sc_hd__conb_1" &&
        [[$pin getMTerm] getName] eq "LO"} {
      set tie $inst
    }
  }
  if {$tie eq ""} { error "Expected tie-low on SRAM addr\[$bit\]" }
  place_inst -name [$tie getName] -location [list 394.68 $y] \
    -orientation $orientation -status FIRM
  puts "PINGPONG_SRAM_TIE addr\[$bit\] [$net getName] [$tie getName] [$tie getLocation]"
}

detailed_placement
check_placement -verbose
