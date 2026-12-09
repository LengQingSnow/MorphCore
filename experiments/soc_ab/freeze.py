"""Archive or restore tested inputs with SHA-256 and deterministic gzip compression."""
from pathlib import Path
import argparse,gzip,hashlib,json,shutil
p=argparse.ArgumentParser()
p.add_argument('mode',choices=('archive','restore'))
p.add_argument('work',type=Path)
args=p.parse_args()
here=Path(__file__).resolve().parent
root=here.parent.parent
stash=here/'frozen'
stash.mkdir(exist_ok=True)
work=args.work
results=here/'results'
inputs=json.loads((results/'inputs.json').read_text())
manifest_file=stash/'sha256.json'
manifest=json.loads(manifest_file.read_text()) if manifest_file.exists() else {}
def digest(path):
    with path.open('rb') as f:
        h=hashlib.sha256()
        for block in iter(lambda:f.read(65536),b''): h.update(block)
    return h.hexdigest()
def source(name,src,dest,expected=None):
    file=stash/(name+'.gz')
    if args.mode=='archive':
        new=digest(src)
        if expected and new!=expected: raise ValueError('source changed '+str(src))
        if name in manifest and manifest[name]!=new: raise ValueError('immutable input changed '+name)
        with src.open('rb') as f, file.open('wb') as o, gzip.GzipFile(filename='',mode='wb',fileobj=o,mtime=0,compresslevel=6) as g:
            shutil.copyfileobj(f,g)
        manifest[name]=new
    else:
        if expected and manifest[name]!=expected: raise ValueError(name)
        dest.parent.mkdir(exist_ok=True,parents=True)
        if dest.exists() and digest(dest) != manifest[name]:
            raise ValueError(f'{dest} already contains a different run; specify a new SOC_AB_WORK.')
        if dest.exists():return
        with gzip.open(file,'rb') as f, dest.open('wb') as o: shutil.copyfileobj(f,o)
        if digest(dest)!=manifest[name]: raise ValueError(name)
for v in ('original','eval6'):
    d=work/v
    source(v+'-soc.v',d/'morphcore_soc.v',d/'morphcore_soc.v',inputs[v]['whole_soc'])
    mapped=Path('results/sky130hd/morphcore_soc/tt_10ns/1_synth.v')
    src=(d/'orfs'/mapped if v=='original' else root/'physical/soc_sky130hd/artifacts'/mapped)
    source(v+'-mapped.v',src,d/'replay'/'1_synth.v',(results/v/'mapped-sha256.txt').read_text().strip())
source('serial_trace.cc',work/'serial_trace.cc',work/'serial_trace.cc')
for name in ('constraint.sdc','config.mk','agent-seed.mk'):
    source(name,root/'physical/soc_sky130hd'/name,work/'replay'/name)
if args.mode=='archive':
    manifest_file.write_text(json.dumps(manifest,indent=2)+'\n')
print(args.mode,'verified',len(manifest),'historical files')
