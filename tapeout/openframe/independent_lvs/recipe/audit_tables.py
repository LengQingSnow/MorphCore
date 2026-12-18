"""Portable verification from recorded KLayout terminal and device tables.
No Docker and no rewriting of the GDS. Run with Python 3.10 or newer.
"""
from pathlib import Path
import gzip, json, tempfile,hashlib,sys,time
from gold import sha,check,RAM,CORE,FRAME
from boundaries import readjson,compare
from graphs import readlayout,libraries,pair
from witness import exact,refine
def reconstruct(base,evidence,out):
    project=Path(base)
    src=Path(evidence)
    cells=src/'layout'
    devices=src/'devices'
    models=project/'independent_lvs/reference/sky130_fd_sc_hd.spice'
    proofs=readjson(src/'compare/leaf-compare.json')
    check(sha(models)==proofs['input_spice_sha256'],'wrong cell reference')
    g=readlayout(cells,devices)
    golden=libraries(project,models)
    check(len(g)==246 and set(g)==set(proofs['results']),'master set changed')
    sumdev=0
    for n in sorted(g):
        a,b,details=pair(golden,g,n)
        r=proofs['results'][n]
        check(r['klayout_match'] and r['net_bijection'] and all(r[k]==v for k,v in details.items()),n)
        if n==RAM:
            with gzip.open(src/'compare/sram-witness.json.gz','rt',encoding='utf8') as f:
                bij=json.load(f)
            check(exact(a,b,bij),'SRAM mapping')
            # Two intentional errors on in-memory data only.
            pins=dict(b[0]);pins['din[1]'],pins['din[0]']=pins['din[0]'],pins['din[1]']
            try:reject=not exact(a,(pins,b[1]),bij)
            except ValueError:reject=True
            check(reject,'SRAM input swap went unnoticed')
            bad=list(b[1]);q=list(bad[0]);q[1]+=1;bad[0]=tuple(q)
            check(not exact(a,(b[0],bad),bij),'1 nm change went unnoticed')
        else:
            bij,ok=refine(a,b,lambda *v:None)
            check(ok and exact(a,b,bij),'graph mismatch',n)
        sumdev+=len(a[1])
    print('Device equivalence',len(g),'cell types,',sumdev,'devices in unique masters.',flush=True)
    del golden,g
    actual=compare(project,src/'intents',cells,src/'probes',out)
    check(actual==readjson(src/'partition.json'),'terminal proof changed')
def main():
    base=Path(__file__).resolve().parents[2]
    start=time.time()
    with tempfile.TemporaryDirectory(prefix="morphcore-proof-") as d:
        reconstruct(base,base/'reports/klayout',Path(d)/'recheck.json')
    print('PASS recorded table replay in %.1f s'%(time.time()-start))
if __name__=='__main__':main()
