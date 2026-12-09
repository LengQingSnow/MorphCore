read_db /out/candidate-upper.odb
puts "ROUTED [design_is_routed]"
drt::check_drc -box {1244800 721400 1249400 723100} -output_file /out/batch-pilot-a.rpt
drt::check_drc -box {1246000 708000 1249000 710000} -output_file /out/batch-pilot-b.rpt
puts "BATCH_WINDOWS_COMPLETE"
