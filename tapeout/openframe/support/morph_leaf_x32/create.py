"""Generate a flat SKY130 HD non-inverting leaf driver using actual HD clkinv geometry.
Internal connection is entirely on met1 with mcon cuts. Units nm.
"""
from pathlib import Path
import klayout.db as k
import sys
src=k.Layout()
src.read('tiles.gds')
assert round(src.dbu*1e6)==1000
l=k.Layout()
l.dbu=src.dbu
name='morph_leaf_x32'
c=l.create_cell(name)
b=k.Box
def L(t):return l.layer(*t)
def rect(t,*xy):c.shapes(L(t)).insert(b(*xy))
def label(t,s,x,y):c.shapes(L(t)).insert(k.Text(s,k.Trans(x,y)))
tiles=[(0,4),(3220,16),(14260,16)]
for x,n in tiles:
 cell=src.cell('sky130_fd_sc_hd__clkinv_'+str(n))
 for j in src.layer_indexes():
  t=src.get_info(j)
  for v in cell.shapes(j).each():
   # Keep all electrically relevant drawing. Remove logical signal port metadata of child cells.
   if v.is_text():
    if v.text.string in ('VNB','VPB','VGND','VPWR') and x==0: c.shapes(L((t.layer,t.datatype))).insert(v.text.transformed(k.Trans(x,0)))
    continue
   if t.layer in (67,68) and t.datatype==16:continue
   c.shapes(L((t.layer,t.datatype))).insert(v,k.Trans(x,0))
w=25300
via=[]
def cut(x,y):
 rect((67,44),x-85,y-85,x+85,y+85)
 via.append((x-85,y-85,x+85,y+85))
cut(2980,1190)
inside=[(2830,1075,5040,1305),(12740,1120,16240,1260)]
for r in inside:rect((68,20),*r)
for x,_ in tiles[1:]:
 for kx in (2440,3280,4135,5050,6050,6900,7770,8625):
  cut(x+kx,1575)
out=(5440,1460,23120,1690)
rect((68,20),*out)
a=(445,1065,2660,1290)
for layer,port,xy in [(67,'A',a),(68,'X',out)]:
 rect((layer,16),*xy)
 label((layer,5),port,(xy[0]+xy[2])//2,(xy[1]+xy[3])//2)
rect((68,16),0,-240,w,240)
rect((68,16),0,2480,w,2960)
# Verify contact coverage against the actual local-interconnect and metal shapes.
for t in [(67,20),(68,20)]:
 r=k.Region(c.begin_shapes_rec(L(t))).merged()
 missing=k.Region(c.begin_shapes_rec(L((67,44))))-r
 assert missing.is_empty(),(t,str(missing)[:480])
for i in l.layer_indexes():
 texts=[v.text.string for v in c.shapes(i).each() if v.is_text()]
 if texts:print(l.get_info(i),texts)
opt=k.SaveLayoutOptions()
opt.gds2_write_timestamps=False
l.write(name+'.gds',opt)
def R(xy):return '        RECT '+' '.join('%.3f'%(v/1000) for v in xy)+' ;\n'
def pin(n,d,u,t,xy,extra=''):
 return f'  PIN {n}\n    DIRECTION {d} ;\n    USE {u} ;\n{extra}    PORT\n      LAYER {t} ;\n'+R(xy)+f'    END\n  END {n}\n'
s=f"""VERSION 5.8 ;
BUSBITCHARS "[]" ;
DIVIDERCHAR "/" ;
MACRO {name}
  CLASS CORE ;
  FOREIGN {name} ;
  ORIGIN 0 0 ;
  SIZE 25.300 BY 2.720 ;
  SYMMETRY X Y ;
  SITE unithd ;
"""
s+=pin('A','INPUT','SIGNAL','li1',a,'    ANTENNAGATEAREA 1.152 ;\n')
s+=pin('X','OUTPUT','SIGNAL','met1',out,'    ANTENNADIFFAREA 9.0418 ;\n')
s+=pin('VGND','INOUT','GROUND','met1',(0,-240,w,240),'    SHAPE ABUTMENT ;\n')
s+=pin('VNB','INOUT','GROUND','pwell',(150,-85,320,85))
s+=pin('VPB','INOUT','POWER','nwell',(-190,1305,w+190,2910))
s+=pin('VPWR','INOUT','POWER','met1',(0,2480,w,2960),'    SHAPE ABUTMENT ;\n')
s+='  OBS\n'
for t,layer,exclude in [((67,20),'li1',[a]),((67,44),'mcon',[]),((68,20),'met1',[out,(0,-240,w,240),(0,2480,w,2960)])]:
 r=k.Region(c.begin_shapes_rec(L(t))).merged()
 for xy in exclude:r-=k.Region(b(*xy))
 s+='    LAYER '+layer+' ;\n'
 for polygon in r.decompose_trapezoids_to_region().each():
  assert polygon.is_box()
  box=polygon.bbox()
  s+=R((box.left,box.bottom,box.right,box.top))
s+=f'  END\nEND {name}\nEND LIBRARY\n'
Path(name+'.lef').write_text(s)
Path(name+'.spice').write_text('''* External terminals in HD CDL order
.subckt morph_leaf_x32 A VGND VNB VPB VPWR X
Xpre A VGND VNB VPB VPWR tmp sky130_fd_sc_hd__clkinv_4
Xleft tmp VGND VNB VPB VPWR X sky130_fd_sc_hd__clkinv_16
Xright tmp VGND VNB VPB VPWR X sky130_fd_sc_hd__clkinv_16
.ends morph_leaf_x32
''')
print('Wrote',name,w,c.bbox())

# Validate substrate and well spacing in the intended powered row context.
tap=l.create_cell('sky130_fd_sc_hd__tapvpwrvgnd_1')
tap.copy_tree(src.cell(tap.name))
fixture=l.create_cell('test_row')
for m,dx in [(tap,0),(c,460),(tap,w+460)]: fixture.insert(k.CellInstArray(m.cell_index(),k.Trans(dx,0)))
l.write('tap_context.gds',opt)
