read_db $::env(AUDIT_ODB)
puts "SNAPSHOT_CONNECTIVITY [design_is_routed]"
write_def $::env(AUDIT_DEF)
