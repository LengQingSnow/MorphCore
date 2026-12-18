"""Check raw OpenSTA output. Surface annotation details separately from slack."""
from pathlib import Path
import sys,re,json
root=Path.cwd()
name=sys.argv[1]
text=(root/(name+'.log')).read_text(encoding='utf8',errors='replace')
metrics={}
accepted=True
for line in text.splitlines():
 if line.startswith('B01_METRICS '+name+' '):
  _,_,c,*items=line.split()
  metrics[c]={k:float(v) for k,v in [s.split('=') for s in items]}
  assert set(metrics[c])=={'setup_wns','setup_tns','hold_wns','hold_tns'}
  for path in ['max-violators','min-violators','electrical','extra']:
   r=(root/(name+'-'+c+'-'+path+'.rpt')).read_text(encoding='utf8',errors='replace')
   metrics[c][path]=r.count('(VIOLATED)')
  for check in ['setup','hold']:
   accepted &= metrics[c][check+'_wns']>=0 and metrics[c][check+'_tns']==0
  accepted &= not any(metrics[c][s] for s in ['max-violators','min-violators','electrical','extra'])
assert list(metrics)==['TT','SS','FF'],list(metrics)
ann=(root/(name+'-annotation.rpt')).read_text(encoding='utf8',errors='replace')
q=re.search(r'ANNOTATION_AUDIT reported=(\d+) checked=(\d+) partial=(\d+) connected_unannotated=(\d+)',text)
assert q and q[1]==q[2] and q[3]==q[4]=='0'
assert 'STA replay finished' in text
report=dict(scenes=metrics,annotation_header=[s for s in ann.splitlines() if s.startswith("Found ")],audit=q[0],timing_electrical_pass=accepted)
print(json.dumps(report,indent=2))
(root/(name+'-summary.json')).write_text(json.dumps(report,indent=2)+'\n',encoding='utf8')
if not accepted:sys.exit(1)
