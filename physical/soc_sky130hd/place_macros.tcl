# place_inst interprets -location as the oriented bounding box's lower left.
# The four banks in each flattened RAM hierarchy are consecutive after dictionary sorting.
set macro_names {}
set block [ord::get_db_block]
foreach inst [$block getInsts] {
  if {[[$inst getMaster] getName] eq "sram22_256x32m4w8"} {
    lappend macro_names [$inst getName]
  }
}
set macro_names [lsort -dictionary $macro_names]
if {[llength $macro_names] != 13} {
  error "Expected thirteen 1 KiB SRAMs; synthesized instances: $macro_names"
}
set slots {
  {90 65}   {490 65}   {90 525}    {490 525}
  {900 65}  {1300 65}  {900 525}   {1300 525}
  {90 985}  {490 985}  {90 1445}   {490 1445}
  {1300 1445}
}
# Match the 13-macro experimental control by netlist, die and SDC.
# Five upper/lower banks and three side banks clear the center for logic.
if {[string match {*_rim_*} $::env(FLOW_VARIANT)]} {
  set slots {
    {45 40} {380 40} {715 40} {1050 40}
    {1385 40} {1385 740} {1385 1455} {1050 1455}
    {715 1455} {380 1455} {45 1455} {45 975}
    {45 515}
  }
}
foreach name $macro_names slot $slots {
  place_inst -name $name -location $slot -orientation R90 -status FIRM
  set bbox [[$block findInst $name] getBBox]
  puts "SOC_SRAM_PLACED $name R90 bbox_dbu=[$bbox xMin],[$bbox yMin],[$bbox xMax],[$bbox yMax]"
}

# Prevent stranded logic beyond the north SRAM row. Each rectangle covers
# exclusively free space between real macro bounding boxes or above the row.
# Signal routes, PDN metal and macro pins remain accessible on every real layer.
if {[string match {*_rim_north_*} $::env(FLOW_VARIANT)]} {
  create_blockage -region {10 1877.88 1710 1910}
  foreach range {{10 45} {336.64 380} {671.64 715} {1006.64 1050} {1341.64 1385} {1676.64 1710}} {
    lassign $range lo hi
    create_blockage -region [list $lo 1455 $hi 1877.88]
  }
}
