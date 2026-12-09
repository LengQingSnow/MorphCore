set base $::env(CLOSURE_BRANCH)
read_db $base/north-original.odb
set block [ord::get_db_block]
set removed 0
foreach obstruction [$block getBlockages] {
  set box [$obstruction getBBox]
  if {[$box yMin] == 1455000 && [$box yMax] == 1877880} {
    odb::dbBlockage_destroy $obstruction
    incr removed
  }
}
if {$removed != 6} {error "Expected six north gap restrictions, removed $removed"}
puts "CLOSURE_E7_NORTH_GAPS_REMOVED $removed"
write_db $base/work/results/sky130hd/morphcore_soc/serial_m_rim_north_eco_10ns/2_floorplan.odb
