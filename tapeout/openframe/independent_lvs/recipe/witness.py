"""Propose native comparator anchors by synchronized graph refinement. Recheck any
result as an exact multiset bijection, preserving terminal types and parallel copies.
"""
from collections import Counter,defaultdict
from graphs import *
def normalized(r,m):
 t,x,y,d,g,*rest=r
 if not rest:
  z=[m[d],m[g]]
  return (t,x,y,*sorted(z)) if t==RES else (t,x,y,*z)
 s,b=rest
 return t,x,y,min(m[d],m[s]),m[g],max(m[d],m[s]),m[b]
def exact(a,b,map_to_b):
 p,dev=a;q,other=b
 l={e for r in dev for e in r[3:]}|set(p.values())
 r={e for row in other for e in row[3:]}|set(q.values())
 check(set(map_to_b)==l and len(l)==len(r) and set(map_to_b.values())==r and all(map_to_b[j]==q[i] for i,j in p.items()),'net coverage')
 identity={i:i for i in r}
 return Counter(normalized(x,map_to_b) for x in dev)==Counter(normalized(x,identity) for x in other)
def refine(a,b,log=print):
 def index(c):
  p,ds=c
  g=defaultdict(list)
  for n in p.values():g[n]
  for row in ds:
   t,x,y,d,gate,*z=row
   if not z:
    g[d].append((t,x,y,3,gate))
    g[gate].append((t,x,y,3 if t==RES else 4,d))
    continue
   s,body=z
   g[d].append((t,x,y,0,s,gate,body))
   g[s].append((t,x,y,0,d,gate,body))
   g[gate].append((t,x,y,1,d,s,body))
   g[body].append((t,x,y,2,d,s,gate))
  return g
 def key(t,lab):
  if len(t)==5:return t[:4]+(lab[t[4]],)
  x,y,z=lab[t[4]],lab[t[5]],lab[t[6]]
  if t[3] and x>y:x,y=y,x
  return t[:4]+(x,y,z)
 g1=index(a);g2=index(b)
 check(len(g1)==len(g2))
 ids1={n:0 for n in g1};ids2={n:0 for n in g2}
 for i,name in enumerate(sorted(a[0]),1):ids1[a[0][name]]=ids2[b[0][name]]=i
 n0=0
 todo1=list(g1);todo2=list(g2)
 while todo1:
  nclass=len(set(ids1.values()))
  d={}
  def move(w,g,c):
   v={}
   for n in w:
    sig=c[n],tuple(sorted(key(r,c) for r in g[n]))
    v[n]=d.setdefault(sig,n0+len(d)+1)
   return v
  r1=move(todo1,g1,ids1);r2=move(todo2,g2,ids2)
  ct=Counter(r1.values())
  check(ct==Counter(r2.values()),'inconsistent connectivity labels',nclass)
  ids1.update(r1);ids2.update(r2)
  todo1=[n for n,v in r1.items() if ct[v]>1]
  todo2=[n for n,v in r2.items() if ct[v]>1]
  n0+=len(ct)
  if nclass==len(set(ids1.values())):break
 m1=defaultdict(list);m2=defaultdict(list)
 for n,i in ids1.items():m1[i].append(n)
 for n,i in ids2.items():m2[i].append(n)
 fixed={arr[0]:m2[c][0] for c,arr in m1.items() if len(arr)==1}
 trial={k:v for i,arr in m1.items() for k,v in zip(sorted(arr),sorted(m2[i]))}
 if exact(a,b,trial):
  log('Full bijection',len(trial),'nets,',len(a[1]),'devices. Forced by topology',len(fixed))
  return trial,True
 # Residual unlabelled nets can be interchangeable (e.g. dummy bitcell Q/QB).
 # Canonicalize each remaining connected component without naming its internal wires.
 from itertools import permutations
 def fragments(devices,bound):
  links=defaultdict(set);parts=defaultdict(list)
  for row in devices:
   active={i for i in row[3:] if i not in bound}
   for n in active:links[n].update(active)
   if active:parts[min(active)].append(row)
  groups=defaultdict(list)
  while links:
   seen=set();pending={next(iter(links))}
   while pending:
    n=pending.pop();seen.add(n);pending.update(links.pop(n)-seen)
   check(len(seen)<=6,'ambiguous component too large',len(seen))
   units=[r for n in seen for r in parts[n]]
   rename={n:bound[n] for r in units for n in r[3:] if n in bound}
   def label(order):
    rename.update((n,'!'+str(i)) for i,n in enumerate(order))
    return tuple(sorted(normalized(r,rename) for r in units))
   sig,order=min((label(q),q) for q in permutations(seen))
   groups[sig].append(order)
  return groups
 a0=fragments(a[1],fixed)
 b0=fragments(b[1],{n:n for n in fixed.values()})
 check(set(a0)==set(b0),'unpaired residual circuit',len(a0),len(b0))
 nfixed=len(fixed)
 for sig,arr in a0.items():
  check(len(arr)==len(b0[sig]),'wrong component multiplicity')
  for ref,lay in zip(sorted(arr),sorted(b0[sig])):
   fixed.update(zip(ref,lay))
 check(exact(a,b,fixed),'full-device and port bijection failed')
 log('Full bijection',len(fixed),'nets',len(a[1]),'devices',nfixed,'topological anchors',sum(len(i) for i in a0.values()),'symmetric components')
 return fixed,True
if __name__=='__main__':
 import sys
 p,hd,z,m=map(Path,sys.argv[1:5])
 l=libraries(p,hd);q=readlayout(z,m)
 a,b,s=pair(l,q,RAM)
 hint,full=refine(a,b)
 print(len(hint),full,flush=True)
 if len(sys.argv)>5:Path(sys.argv[5]).write_text(json.dumps(dict(mapping=hint,full=full)),encoding='utf8')

