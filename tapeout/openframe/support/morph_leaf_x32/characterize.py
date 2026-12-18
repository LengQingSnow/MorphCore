"""Drive ngspice in batch. Never substitute predicted points for simulator failures."""
import os,re,sys,subprocess,csv,time
from pathlib import Path
types={'SS':('ss',1.6,100),'TT':('tt',1.8,25),'FF':('ff',1.95,-40)}
slews=[.008,.03,.08,.15,.3,.6,1.,1.5]
loads=[.005,.05,.125,.22,.26,.33,.38,.50,.65]
if 'test' in sys.argv:slews=[.08,.3,.6];loads=[.22,.33,.38]
def run(which):
 c,V,T=types[which]
 pdk=Path(os.environ['SPICE_SCRIPTS'])
 net=Path('rc.spice').read_text()
 assert len(re.findall('^X',net,re.M))==90 and len(re.findall('^R',net,re.M))>100
 sub='.subckt DUT A X VNB VPB VGND VPWR\n'+net+'\n.ends DUT\n'
 s=f'''* actual extracted SKY130 coalesced leaf {which}
.lib "{pdk}/sky130.lib.spice" {c}
.temp {T}
.option reltol=0.0002 abstol=1e-14 vntol=0.2u method=gear maxord=2
{sub}
Vcc supply 0 {V}
Va a 0 DC 0 PULSE(0 {V} 3n 0.1n 0.1n 7n 24n)
X0 a x 0 supply 0 supply DUT
Cl x 0 .1p
.control
set noaskquit
set numdgt=12
save v(a) v(x) i(Va) i(Vcc)
op
let leakage_low = -1e9*{V}*i(Vcc)
print leakage_low
destroy $curplot
alter @va[dc] = {V}
op
let leakage_high = -1e9*{V}*i(Vcc)
print leakage_high
destroy $curplot
alter @va[dc] = 0
'''
 ns=[]
 for slew in slews:
  t=slew/.6
  w=7-t
  for load in loads:
   s+=f'''
echo POINT {slew} {load}
alter @va[pulse] = [ 0 {V} 3n {t:.10g}n {t:.10g}n {w:.10g}n 24n ]
alter cl = {load}p
tran 6p 17n 0 12p
'''
   ns=[]
   for sig,pc in [('a',50),('x',10),('x',20),('x',50),('x',80),('x',90)]:
    for edge,word in [('r','rise'),('f','fall')]:
     key=f'{sig}{pc}{edge}';ns.append(key)
     s+=f'meas tran {key} WHEN v({sig})={V*pc/100:.10g} {word}=1 TD={2.8 if edge=="r" else 9.9}n\n'
   for key,expr in [('qir','INTEG i(Va) from=2.7n to=9.9n'),('qif','INTEG i(Va) from=9.9n to=16.9n'),('qvr','INTEG i(Vcc) from=2.7n to=9.9n'),('qvf','INTEG i(Vcc) from=9.9n to=16.9n'),('iv0','AVG i(Vcc) from=2.5n to=2.95n'),('iv1','AVG i(Vcc) from=9.4n to=9.9n')]:
    ns.append(key)
    s+=f'meas tran {key} {expr}\n'
   s+='destroy $curplot\n'
 s+='quit\n.endc\n.end\n'
 prefix=('sample-' if 'test' in sys.argv else '')+which
 Path(prefix+'.cir').write_text(s)
 with open(prefix+'.log','w') as f:subprocess.run([os.environ['NG'],'-b',prefix+'.cir'],stdout=f,stderr=f,check=True)
 out=Path(prefix+'.log').read_text(errors='replace')
 pts=out.split('POINT ')[1:];assert len(pts)==len(slews)*len(loads)
 rows=[]
 for p in pts:
  a,b=map(float,p.splitlines()[0].split())
  r={k:float(re.search('(?m)^'+k+r'\s*=\s*([-+.0-9eE]+)',p)[1]) for k in ns}
  assert abs((r['a50f']-r['a50r'])*1e9-7)<.002 and abs((r['a50r']*1e9-3)*1.2-a)<.002
  d={'slew':a,'load':b}
  for e,z in [('r','rise'),('f','fall')]:
   d['cell_'+z]=(r['x50'+e]-r['a50'+e])*1e9
   for j,k in [(20,''),(10,'_10_90')]:
    d[z+'_transition'+k]=abs(r['x'+str(j)+e]-r['x'+str(100-j)+e])*1e9
   d[z+'_cin']=abs(r['qi'+e])*1e12/V
   d[z+'_energy']=-r['qv'+e]*1e12*V-(b*V*V if e=='r' else 0)
  d['leak0'],d['leak1']=[float(re.search('(?m)^leakage_'+key+r'\s*=\s*([-+.0-9eE]+)',out)[1]) for key in ('low','high')]
  assert r['x10f']>r['x90f'] and r['x10r']<r['x90r']
  assert all(d[j]>0 for j in ['cell_rise','cell_fall','rise_transition','fall_transition','rise_cin','fall_cin'])
  assert max(d[k] for k in d if "transition" in k)<2
  rows.append(d)
  if a==.08 and b in [.22,.33]:print(which,d,flush=True)
 with open(prefix+'.csv','w') as f:
  writer=csv.DictWriter(f,fieldnames=rows[0]);writer.writeheader();writer.writerows(rows)
 print('COMPLETE',which,len(rows),flush=True)
for c in sys.argv[1:]:
 if c in types:run(c)
