"""Replay the independent view with the locked offline Docker image.
No registry pull. A new directory is mandatory. All input mounts are read only.
"""
import sys,shutil,os,subprocess,argparse,json,hashlib
from pathlib import Path
from gold import CORE,FRAME,sha,check
from boundaries import compare
from spice_view import cvc_export
from audit_tables import reconstruct
R=Path(__file__).resolve().parent
P=R.parents[1]
ARCHIVE=P/'reports/klayout'
LOCK='sha256:0cfbfb77d13dc430b7212390488871dbddd15a333d1d019ee88459b8dd09c3c9'
def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--out',required=True,type=Path,help='empty path outside the unpacked release, must not already exist')
    parser.add_argument('--extract',action='store_true',help='regenerate the KLayout database directly from the GDS')
    parser.add_argument('--kit',type=Path,help='include CVC, requires the separate offline tool environment')
    a=parser.parse_args()
    work=a.out.resolve()
    check(not work.exists() and P not in work.parents and work!=P,work)
    check(work.parent.is_dir() and shutil.disk_usage(work.parent).free>2**31,'allow at least 2 GiB free')
    subprocess.run([sys.executable,'-B',str(P/'verify_release.py')],cwd=P,check=True)
    image=subprocess.check_output(['docker','image','inspect',LOCK,'--format','{{.Id}}'],text=True).strip()
    check(image==LOCK,'local EDA image ID')
    helpers=[]
    def mount(local,target,ro=True):
        check(Path(local).is_dir() and ',' not in str(local),local)
        return ['--mount',f'type=bind,source={local},target={target}'+(',readonly' if ro else '')]
    if a.kit:
        kit=a.kit.resolve(strict=True)
        for row in (ARCHIVE/'oeb/input.sha256').read_text().splitlines():
            h,path=row.split(None,1)
            if path.startswith('/job/verification/'):
                check(sha(kit/path.removeprefix('/job/verification/'))==h,'CVC tool mismatch',path)
        helpers=mount(kit,'/job/verification')
    work.mkdir()
    def phase(name,script,*args):
        print('Starting',name,flush=True)
        out=work/name;out.mkdir()
        cmd=['docker','run','--rm','--init','--pull=never','--network=none','--read-only','--cpus=4',
             '--memory=6550m','--memory-swap=6550m','--tmpfs','/tmp:rw,exec,size=340m',
             '-e','HOME=/tmp','-e','QT_QPA_PLATFORM=offscreen','-e','PYTHONDONTWRITEBYTECODE=1']
        cmd+=mount(P,'/job/package')+mount(R,'/job/klvs/recipe')+mount(work,'/job/scratch/klvs')
        if name=='oeb':cmd+=helpers
        cmd+=mount(out,'/out',False)+['--entrypoint','/bin/bash',LOCK,'/job/klvs/recipe/container.sh',script,*args]
        ret=subprocess.run(cmd).returncode
        if (out/'run.log').exists():print((out/'run.log').read_text(errors='replace')[-1500:],flush=True)
        check(ret==0 and (out/'rc.txt').read_text().strip()=='0','phase failed',name)
    if a.extract:phase('physical','physical.sh')
    else:
        src=ARCHIVE/'physical'
        (work/'physical').mkdir()
        for f in ['derived.l2n.gz','derived.sha256']:shutil.copyfile(src/f,work/'physical'/f)
    phase('intents','odb.sh')
    phase('layout','reload.sh','physical','decode')
    phase('devices','geom.sh','physical')
    phase('probes','probes.sh','physical')
    phase('compare','native.sh','layout','devices')
    compare(P,work/'intents',work/'layout',work/'probes',work/'partition.json')
    phase('chip','chip.sh','intents','layout','devices','probes')
    dest=work/'spice';dest.mkdir()
    cvc_export(P,work/'intents',work/'layout',work/'devices',work/'probes',work,dest)
    reconstruct(P,work,work/'recheck.json')
    q=json.loads((work/'chip/hierarchical-match.json').read_text())
    check(q==json.loads((ARCHIVE/'chip/hierarchical-match.json').read_text()),'hierarchical result changed')
    if helpers:
        phase('oeb','check_oeb.sh','spice')
        result=json.loads((work/'oeb/oeb.json').read_text())
        check(result['report']['summary']==json.loads((ARCHIVE/'oeb/oeb.json').read_text())['report']['summary'],'OEB outcome changed')
    print('Replayed KLayout independent LVS', 'and CVC OEB' if helpers else '(OEB not requested)',work)
if __name__=='__main__':main()
