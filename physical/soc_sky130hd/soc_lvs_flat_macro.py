"""Substitute verified GDS hierarchy flattening only at the SRAM master boundary."""
import pya

layout = pya.Layout()
layout.read(input_gds)
flat = pya.Layout()
flat.read(flat_gds)
name = "sram22_256x32m4w8"
macro = layout.cell(name)
source = flat.top_cell()
assert macro and source.name == name and layout.dbu == flat.dbu
top = layout.cell(top_name)
refs = sum(1 for inst in top.each_inst() if inst.cell_index == macro.cell_index())
assert refs == int(count), (refs, count)
before = macro.bbox()
macro.clear()
macro.copy_tree(source)
assert macro.bbox() == before and not list(macro.each_inst())
options = pya.SaveLayoutOptions()
options.select_cell(top.cell_index())
layout.write(output_gds, options)
print(f"Kept routed top {top.name}, {refs} SRAM instances and original master bbox {before}.")
