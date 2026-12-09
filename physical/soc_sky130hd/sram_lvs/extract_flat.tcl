drc off
gds readonly true
gds rescale false
gds read $::env(GDS)
load $::env(TOP) -dereference
select top cell
# Resolve cell-to-cell well/substrate connectivity in the combined geometry.
flatten -dotoplabels $::env(FLAT)
load $::env(FLAT)
select top cell
extract do local
extract no capacitance
extract no coupling
extract no resistance
extract all
ext2spice lvs
ext2spice hierarchy off
ext2spice global off
ext2spice subcircuit top on
ext2spice -o $::env(OUTSPICE) $::env(FLAT)
quit -noprompt
