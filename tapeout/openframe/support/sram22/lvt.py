"""Candidate process marker adjustment. Requires original, unmodified DRC report.
The input master remains untouched. No cells and no conductors are deleted."""
from xml.etree import ElementTree as ET
from pathlib import Path
import klayout.db as k, re, json,sys,hashlib
mode=int(sys.argv[1]) if len(sys.argv)>1 else 0
def digest(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
d=k.Layout();d.read('sram22.gds')
c=d.top_cell()
assert c.name=='sram22_256x32m4w8' and abs(d.dbu-0.001)<1e-12
def r(l,a):
 i=d.find_layer(l,a)
 return k.Region(c.begin_shapes_rec(i)).merged() if i is not None else k.Region()
lv=r(125,44)
poly=r(66,20);act=r(65,20);well=r(64,20);gate=act&poly
added=k.Region(); boxes=[]
for marker in ET.parse('sram22.lyrdb').iter('item'):
 assert marker.findtext('category').strip("'")=='lvtn.ENC.2'
 s=marker.findtext('values/value')
 x,y,xx,yy,X,Y,XX,YY=map(lambda v:round(float(v)*1000),re.findall(r'[\d.]+',s))
 assert y==yy and Y==YY and Y-y==20 and X-XX==110 and X-x==360
 box=k.Box(XX,y-mode,X,Y)
 boxes.append([box.left,box.bottom,box.right,box.top])
 added.insert(box)
assert len(boxes)==46 and added.merged().count()==46
assert (added&lv).is_empty()
assert (added&(poly|act|well|r(65,44))).is_empty()
# Gate classes use different SKY130 rules. pFET spacing lvtn.3b is 235 nm.
# lvtn.4b is enclosure of the existing LVT gate by at least 180 nm.
assert (added&(gate&well).sized(235)).is_empty()
assert (added&(gate-lv-well).sized(235)).is_empty()
assert (added&(gate&lv).sized(180)).is_empty()
assert ((gate&(lv+added))^(gate&lv)).is_empty()
assert all(v%5==0 for b in boxes for v in b)
name=f'sram22_u{mode}'
dest=name+'.gds'
opt=k.SaveLayoutOptions();opt.gds2_write_timestamps=False
c.shapes(d.find_layer(125,44)).insert(added)
d.write(dest,opt)
delta=dict(source=digest('sram22.gds'),drc=digest('sram22.lyrdb'),candidate=digest(dest),units='nm',layer=[125,44],added=boxes,area_um2=added.area()*1e-6,removed_area_um2=0)
Path(name+'.json').write_text(json.dumps(delta,indent=2)+'\n')
print('LVT Delta',len(boxes),delta['area_um2'])
