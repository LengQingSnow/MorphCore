proc insert_frame_reset {master nm port inner} {
  # Work on the in-memory timing view only. Do not re-export this as physical data.
  set block [ord::get_db_block]
  set term [$block findBTerm $port]
  set oldnet [$term getNet]
  if {[$oldnet getName] ne $port} {error "reset root name differs"}
  set dst [odb::dbNet_create $block $inner]
  if {$dst eq "NULL"} {error "net collision"}
  set libm [[ord::get_db] findMaster $master]
  if {$libm eq "NULL"} {error "missing master $master"}
  set instance [odb::dbInst_create $block $libm $nm]
  set sinks [$oldnet getITerms]
  if {[llength $sinks]<1} {error "reset has no sinks"}
  foreach it $sinks {
    $it disconnect
    $it connect $dst
  }
  [$instance findITerm A] connect $oldnet
  [$instance findITerm X] connect $dst
  puts "STA_FRAME reset_driver=$nm cell=$master sinks=[llength $sinks] external=$port internal=$inner"
}
