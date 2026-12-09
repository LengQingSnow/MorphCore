read_db /closure/pre-drt.odb
write_def /closure/pre-drt.def
set block [ord::get_db_block]
set count 0
foreach net [$block getNets] {
  if {![$net isSpecial] && [llength [$net getGuides]]} {incr count}
}
puts "DRT_INPUT_GUIDED $count"
