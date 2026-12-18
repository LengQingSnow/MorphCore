"""Check all 26 SRAM clock/reset outputs in the log.
OpenSTA uses threshold rescaling between Liberty libraries. As an additional
test, project ngspice 10-90% measurements by bilinear interpolation, assuming
the larger of the two net capacitances is lumped at the driver, and add any
positive OpenSTA receiver-minus-scaled-driver slew increment. This independent
engineering screen does not replace receiver pin or wire checks."""
from pathlib import Path
import csv,math,re,sys,json
from functools import lru_cache
root=Path(__file__).resolve().parents[1]
log=sys.argv[1]
modes=sys.argv[2:] or ['SS']
@lru_cache(None)
def lut(mode):
 with (root/'support/morph_leaf_x32'/f'{mode}.csv').open() as f:
  data=[{n:float(v) for n,v in row.items()} for row in csv.DictReader(f)]
 grid={(r['slew'],r['load']):r for r in data}
 return sorted(set(k[0] for k in grid)),sorted(set(k[1] for k in grid)),grid
def weights(x,ax):
 if x<ax[0] or x>ax[-1]: raise ValueError(f'outside table range {x}, {ax}')
 for a,b in zip(ax,ax[1:]):
  if x<=b:
   u=(x-a)/(b-a)
   return ((a,1-u),(b,u))
def measure(mode,slew,cap,direction):
 x,y,grid=lut(mode)
 return sum(u*v*grid[i,j][direction+'_transition_10_90'] for i,u in weights(slew,x) for j,v in weights(cap,y))
def slew(line):
 a,b,c,d=map(float,re.search(r'\^ ([.\d]+):([.\d]+) v ([.\d]+):([.\d]+)',line).groups())
 return max(a,b),max(c,d)
f=(Path.cwd()/f'{log}.log').read_text(encoding='utf8',errors='replace').splitlines()
rows=[];scene=modes[0]
for i,s in enumerate(f):
 if s.startswith('LEAF_SCENE '):scene=s.split()[1]
 if not s.startswith('ELECTRICAL_LIMIT '):continue
 _,who,pin,net=s.split()
 ports=[slew(f[k]) for k in range(i+1,i+4)]
 cap=max(float(n) for n in next(w for w in f[i+4:i+13] if 'Total capacitance:' in w).split(':')[-1].strip().split('-'))
 pair=[]
 for col,edge in enumerate(('rise','fall')):
  a,b,c=[z[col] for z in ports]
  pair.append(measure(scene,a,cap,edge)+max(c-b*80/60,0.))
 maxin=max(ports[0]);out=max(ports[2]); mx=max(pair)
 rows.append(dict(scene=scene,cell=who,pin=pin,net=net,cap_pf=cap,input_ns=maxin,
        sta_pin_ns=out,est10_90_ns=mx,pass_screen=(cap<=.36 and maxin<=.6 and out<=.351 and mx<=.351)))
assert rows and len(rows)==26*len(modes)
for m in modes:
 group=[r for r in rows if r['scene']==m]
 assert len(set(r['pin'] for r in group))==26
 for typ in ['clk','rstb']:
  q=[r for r in group if r['pin'].endswith('/'+typ)]
  assert len(q)==13
  print(m,typ,'peaks',*[k+('=%.6f'%max(r[k] for r in q)) for k in ('cap_pf','input_ns','sta_pin_ns','est10_90_ns')], 'violations',sum(not r['pass_screen'] for r in q))
with (Path.cwd()/f'{log}-leaf-qualification.csv').open('w',newline='') as out:
 w=csv.DictWriter(out,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
if not all(r['pass_screen'] for r in rows):sys.exit(1)
