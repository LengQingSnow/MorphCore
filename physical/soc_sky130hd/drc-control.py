"""Place a deliberately narrow LI shape outside SRAM and one inside a marked core."""
import pya
layout = pya.Layout()
layout.dbu = 0.001
top = layout.create_cell("drc_control")
li = layout.layer(67,20)
ce = layout.layer(81,2)
top.shapes(li).insert(pya.Box(0,0,1000,100))
top.shapes(ce).insert(pya.Box(2500,0,5000,1500))
top.shapes(li).insert(pya.Box(3000,500,4000,600))
layout.write(out)
