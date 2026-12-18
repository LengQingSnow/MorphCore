drc off
gds read tap_context.gds
load test_row
select top cell
expand
drc style drc(full)
drc on
drc check
drc catchup
puts "CELL_DRC [drc listall why]"
puts "CELL_DRC_COUNT [drc list count total]"
drc off
load morph_leaf_x32
select top cell
expand
extract do capacitance
extract do coupling
extract all
ext2spice lvs
ext2spice scale off
ext2spice cthresh 0
ext2spice merge conservative
ext2spice -o extracted.spice
ext2spice lvs
ext2spice scale off
ext2spice -o lvs.spice
ext2sim labels on
ext2sim
extresist threshold 0
extresist minresist 0
extresist mindelay 0
extresist prune 0
extresist simplify off
extresist all
ext2spice lvs
ext2spice hierarchy off
ext2spice extresist on
ext2spice scale off
ext2spice cthresh 0
ext2spice -o rc.spice
quit -noprompt
