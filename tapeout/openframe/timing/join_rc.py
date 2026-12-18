"""Stitch nominal-RC OpenRCX blocks at 20 physical ports without changing core netlist.
The core port names stand for the corresponding OpenFrame *digital* frame pins in
the combined view. Do not treat this as a new extraction of a package or pad ring.
"""
from pathlib import Path
import sys, csv, json, re
from collections import defaultdict
core,frame,pinfile,dst=map(Path,sys.argv[1:])
if dst.resolve() in {core.resolve(),frame.resolve()}: raise ValueError('Output must be distinct')
if dst.exists(): raise FileExistsError(dst)
ports={r['macro_port']:r['wrapper_port'] for r in csv.DictReader(pinfile.read_text(encoding='utf-8-sig').splitlines()) if r['direction'].startswith(('INPUT','OUTPUT'))}
assert len(ports)==20, ports
def check_units(h):
 for token in ['*C_UNIT 1 PF','*R_UNIT 1 OHM','*DELIMITER :','"PIN_CAP NONE"']:
  if token not in h:raise ValueError('unexpected SPEF format '+token)
def parts(block):
 pre,r=block.split('*RES\n')
 head,c=pre.split('*CAP\n')
 return head,[l.split()[1:] for l in c.splitlines() if l.strip()],[l.split()[1:] for l in r.split('*END')[0].splitlines() if l.strip()]
frame_data=frame.read_text(encoding='ascii')
check_units(frame_data)
pieces=frame_data.split('*D_NET ')
fmap=dict(re.findall(r'(?m)^(\*\d+)\s+(\S+)$',pieces[0]))
ext={}
buffered=any(v=='u_resetbuf' for v in fmap.values())
rst_id='*80000001'
buf_id='*80000002'
line_in=None
driver=None
def join_reset_input(block):
 key,total=block.splitlines()[0].split()
 h,c,r=parts(block)
 tok,model=re.search(r'(?m)^\*I (\*\d+):A I \*D (\w+)',h).groups()
 assert fmap[tok]=='u_resetbuf'
 assert model=='sky130_fd_sc_hd__buf_16'
 assert len(re.findall(r'(?m)^\*I ',h))==1
 assert all(len(t)==2 for t in c)
 assert abs(sum(float(t[-1]) for t in c)-float(total))<2e-5
 return ('*D_NET '+block).replace(tok+':A',buf_id+':A').replace(key+':',rst_id+':').replace('*D_NET '+key+' ','*D_NET '+rst_id+' ').replace('resetb_l','rst_ni'),model
for block in pieces[1:]:
 if buffered and '*P resetb_l ' in block:
  line_in,driver=join_reset_input(block)
 if '*D morphcore_soc' not in block:continue
 sig,tot=block.splitlines()[0].split()
 bterm=fmap[sig]
 hdr,caps,res=parts(block)
 inst,ipin=re.search(r'(?m)^\*I (\*\d+):(\S+) [IO] \*D morphcore_soc',hdr).groups()
 assert fmap[inst]=='mprj' and ipin not in ext
 if buffered and ipin=='rst_ni':
  assert bterm=='rst_buf_n'
  tok,model=re.search(r'(?m)^\*I (\*\d+):X O \*D (\w+)',hdr).groups()
  assert fmap[tok]=='u_resetbuf' and model=='sky130_fd_sc_hd__buf_16'
  assert len(re.findall(r'(?m)^\*I ',hdr))==2
  ext[ipin]=(tok+':X',inst+':'+ipin,float(tot),caps,res)
  continue
 assert ports[ipin]==bterm
 assert len(re.findall(r'(?m)^\*I ',hdr))==1 and len(re.findall(r'(?m)^\*P ',hdr))==1
 ext[ipin]=(bterm,inst+':'+ipin, float(tot),caps,res)
assert set(ports)==set(ext)
report={}
def stitch(b,port,key):
 bterm,link,extra,c,r=ext[port]
 h,cc,rr=parts(b)
 assert '*P '+port+' ' in h
 old=float(h.split()[2])
 n=900000000
 def newnode():
  nonlocal n
  n+=1
  name=key+':'+str(n)
  assert name not in b
  return name
 junction=newnode()
 def translate(s): return junction if s==port else s
 cc=[[*(translate(s) for s in line[:-1]),line[-1]] for line in cc]
 rr=[[*(translate(s) for s in line[:-1]),line[-1]] for line in rr]
 mp={bterm:port,link:junction}
 if buffered and port=='rst_ni':
  assert line_in and driver
  mp[bterm]=buf_id+':X'
  h=h.replace('*P rst_ni I','*I '+buf_id+':X O *D '+driver)
  assert '*I '+buf_id+':X' in h
 edges=defaultdict(list)
 for a,v,o in r:
  for k in [a,v]:
   if k not in mp:mp[k]=newnode()
  edges[a].append(v)
  edges[v].append(a)
  rr.append([mp[a],mp[v],o])
 seen=set()
 stack=[bterm]
 while stack:
  node=stack.pop()
  if node in seen:continue
  seen.add(node)
  stack.extend(edges[node])
 assert seen==set(mp) and link in seen
 grounded=defaultdict(float)
 coupling=0.
 for line in c:
  # Wrapper coupling to a neighbouring trace is grounded at factor 1.0
  # on THIS side only. The opposite D_NET carries its own copy.
  hit=[s for s in line[:-1] if s in mp]
  assert len(hit)==1, (hit,line)
  grounded[mp[hit[0]]]+=float(line[-1])
  if len(line)==3: coupling+=float(line[-1])
 assert abs(sum(grounded.values())-extra)<2e-5, (port,extra,grounded)
 for i,line in enumerate(cc):
  if len(line)==2 and line[0]==junction:
   cc[i][1]='%.12g'%(float(line[1])+grounded.pop(junction,0.))
 cc += [[s,'%.12g'%v] for s,v in grounded.items()]
 report[port]=dict(frame=bterm,core_pF=old,frame_pF=extra,combined_pF=old+extra,wrapper_grounded_coupling_pF=coupling,wrapper_sum_ohm=sum(float(l[-1]) for l in r),nodes=len(mp),resistors=len(r))
 h='*D_NET '+key+' %.12g\n'%(old+extra)+h.split('\n',1)[1]
 def fmt(rows):return ''.join(str(i)+' '+' '.join(row)+'\n' for i,row in enumerate(rows,1))
 return h+'*CAP\n'+fmt(cc)+'*RES\n'+fmt(rr)+'*END\n'
def main():
 names={}
 with core.open(encoding='ascii') as f,dst.open('x',encoding='ascii',newline='\n') as out:
  head=''
  for line in f:
   if line.startswith('*D_NET '):break
   if line.startswith('*NAME_MAP'):check_units(head)
   if len(head)<2048:head+=line
   kv=line.split()
   if len(kv)==2 and kv[1] in ports:names[kv[0]]=kv[1]
   if buffered and line.startswith('*NAME_MAP'):
    out.write(line+rst_id+' rst_ni\n'+buf_id+' u_resetbuf\n')
    continue
   if buffered and len(kv)==2 and kv[1]=='rst_ni':line=kv[0]+' frame_rst_core\n'
   if kv:assert kv[0] not in [buf_id,rst_id]
   out.write(line)
  while line:
   if line.startswith('*D_NET ') and line.split()[1] in names:
    k=line.split()[1]
    block=[line]
    for l in f:
     block.append(l)
     if l.startswith('*END'):break
    port=names[k]
    assert port not in report
    out.write(stitch(''.join(block),port,k))
   else:out.write(line)
   line=next(f,'')
  if buffered:
   out.write('\n'+line_in.strip()+'\n')
   report['rst_ni'].update(frame='rst_buf_n',entry='resetb_l',driver=driver,preBuffer_pF=float(line_in.split()[2]))
 assert set(report)==set(ports), list(report)
 dst.with_suffix('.stitched.json').write_text(json.dumps(report,indent=2,sort_keys=True)+'\n')
 print('RC_STITCH verified',len(report),'ports on',core.name,'and',frame.name)
if __name__=='__main__':main()
