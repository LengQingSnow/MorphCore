read_db /fill/fill-only.odb
puts "FILL_SIGNALS_ROUTED [design_is_routed]"
foreach net {VDD VSS} {
  set ok [check_power_grid -net $net -error_file /fill/pdn-$net.rpt]
  puts "FILL_POWER_RESULT $net $ok"
  if {!$ok} {error "Power grid connectivity failure $net"}
}
