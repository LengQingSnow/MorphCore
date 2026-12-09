drc off
gds readonly true
gds rescale false
gds read $::env(HD_GDS)
set f [open $::env(HD_MASTERS)]
set masters [split [string trim [read $f]] "\n"]
close $f
extract do local
extract no capacitance
extract no coupling
extract no resistance
foreach cell $masters {
  load $cell -dereference
  select top cell
  extract all
  ext2spice lvs
  ext2spice subcircuit top on
  ext2spice global off
  ext2spice -o $cell.layout.spice $cell
}
quit -noprompt

