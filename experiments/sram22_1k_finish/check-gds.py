import pya

layout = pya.Layout()
layout.read("/work/results/sky130hd/sram22_probe/tt_10ns/6_final.gds")
top = layout.cell("sram22_probe")
macro = layout.cell("sram22_256x32m4w8")
if top is None or macro is None or macro.bbox().empty():
    raise RuntimeError("Missing top cell or SRAM geometry")
matches = [inst for inst in top.each_inst() if inst.cell_index == macro.cell_index()]
if len(matches) != 1:
    raise RuntimeError(f"Expected one SRAM instance, found {len(matches)}")
print(f"SRAM_GDS_MERGED cell={macro.name} transform={matches[0].trans} bbox={macro.dbbox()}")
