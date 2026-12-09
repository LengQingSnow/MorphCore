set out /out/guided-a-20261204
read_db /out/candidate-upper.odb
drt::check_drc -box {1244800 721400 1249400 723100} -output_file $out/baseline-a.rpt
drt::check_drc -box {1249000 733000 1256000 739000} -output_file $out/baseline-net14100.rpt
puts "GUIDED_BASE_DRC_COMPLETE"
