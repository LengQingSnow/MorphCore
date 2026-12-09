read_db /out/candidate-upper.odb
puts "ROUTED [design_is_routed]"
drt::check_drc -box {1249000 733000 1256000 739000} -output_file /out/upper-after-hotspot.rpt
drt::check_drc -box {1181800 685600 1195100 746100} -output_file /out/upper-after-corridor.rpt
write_def /out/after-upper.def
puts "UPPER_AUDIT_COMPLETE"
