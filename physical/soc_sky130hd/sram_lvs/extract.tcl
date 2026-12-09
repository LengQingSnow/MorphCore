drc off
gds readonly true
gds rescale false
gds read $::env(GDS)
load $::env(TOP) -dereference
select top cell
extract do local
extract no capacitance
extract no coupling
extract no resistance
extract unique
extract all
ext2spice lvs
ext2spice subcircuit top on
ext2spice hierarchy on
ext2spice global off
ext2spice -o $::env(OUTSPICE) $::env(TOP)
quit -noprompt
