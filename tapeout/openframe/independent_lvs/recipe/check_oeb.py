"""Run only cf-precheck 1.4.0's OpenFrame OEB stage on an existing netlist.
No GDS extraction fallback. The default platform precheck is a different flow.
"""
from pathlib import Path
import os,sys,logging,json,hashlib,re,shutil,importlib.metadata
from cf_precheck.checks.oeb import Oeb
logging.basicConfig(format='%(levelname)s %(message)s',level=logging.INFO)
top='openframe_project_wrapper'
def digest(p):
    h=hashlib.sha256()
    with p.open('rb') as fd:
        for b in iter(lambda:fd.read(1<<20),b''):h.update(b)
    return h.hexdigest()
def must(cond,*args):
    if not cond:raise ValueError(args)
def main():
    package=Path('/job/package')
    kit=Path(os.environ['KIT'])
    stage=Path.cwd()
    cfg=package/'.cf/project.json'
    version=importlib.metadata.version('cf-precheck')
    must(version=='1.4.0',version)
    info=json.loads(cfg.read_text())['project']
    must(info['type']=='openframe',info['type'])
    src=Path(sys.argv[1])
    report=stage/'outputs/reports'
    report.mkdir(parents=True,exist_ok=False)
    sp=report/(top+'.gds.spice.gz')
    index=json.loads((src/'spice-index.json').read_text())
    gds=package/'gds'/(top+'.gds')
    must(digest(gds)==index['gds'])
    shutil.copyfile(src/sp.name,sp)
    must(sp.is_file() and digest(sp)==index['sha256'] and sp.stat().st_size==index['bytes'])
    checker=Oeb(dict(input_directory=package,output_directory=stage,pdk_path=kit/'pdk/sky130A'),info)
    must(checker.design_name==top and checker._report_path().parent==sp.parent,'OEB staging failed')
    # cf-precheck detects the existing SPICE and passes --noextract itself.
    result=checker.run()
    print('cf-precheck',version,'OEB',result,checker.details,flush=True)
    dat=dict(cf_precheck=version,passed=result,details=checker.details,report=checker.report,
             input_type='KLayout device and interconnect extraction',spice_sha256=digest(sp),
             gds_sha256=index['gds'],check_scope='standalone OEB, no prior Magic extraction')
    (stage/'oeb.json').write_text(json.dumps(dat,indent=2,sort_keys=True)+'\n')
    must(result and not checker.report.get('parse_error'),checker.details)
    info=checker.report['summary']
    must(info['total']==44 and info['errors']==0,info)
    must(dat['spice_sha256']==index['sha256'])
    log=(stage/'logs/cvc.oeb.log').read_text(errors='replace')
    must(log.count('CVC: End:')==1,'CVC completion missing')
    raw=(stage/'logs/OEB_check.log').read_text(errors='replace')
    bad=[row for row in raw.splitlines() if row.startswith(('** ERROR:', 'ERROR:', 'WARNING: unsupported devices'))]
    must(not bad,'CDL parsing did not finish cleanly',bad[:3])
    total=sum(index['expanded_devices'].values())+len(index['port_aliases'])
    must(raw.count('CVC: End:')==1 and f'{total}({total}) devices.' in raw,'CVC coverage',total)
    must(not (stage/'tmp_oeb/ext/ext.log').exists(),'unexpected fallback extraction')
main()
