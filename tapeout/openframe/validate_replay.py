"""Reconcile the frozen timing inputs with the three single-scene runs."""
import csv
import math
import re

def needed(ok, what):
    if not ok:
        raise ValueError(what)

def check_frozen(rows, hashes):
    paths=set()
    for line in rows.splitlines():
        sig,name=line.split("  ",1)
        needed(name not in paths and re.fullmatch('[0-9a-f]{64}',sig) and hashes.get(name)==sig,
               'Timing input mismatch '+name)
        paths.add(name)
    needed(len(paths)==25 and {'sdc/frame_timing.sdc','timing/run.sh','spef/morphcore_soc.spef',
            'spef/openframe_project_wrapper.spef','odb/morphcore_soc.odb'}<=paths,'Frozen timing input set')

def check_run(scene, raw, recorded, leaf_csv):
    tag='check50'+scene.lower()
    metrics=[row.split() for row in raw.splitlines() if row.startswith('B01_METRICS ')]
    needed(len(metrics)==1 and metrics[0][1:3]==[tag,scene] and raw.strip().endswith(tag+' done'),
           'Unexpected or incomplete scene '+scene)
    needed(not re.search(r'\[ERROR|STA-1140',raw) and
           raw.count('ANNOTATION_AUDIT reported=391 checked=391 partial=0 connected_unannotated=0')==1,
           scene+' annotation or library check')
    values=dict(v.split('=',1) for v in metrics[0][3:])
    for term in ('setup_wns','setup_tns','hold_wns','hold_tns'):
        v=float(values[term])
        needed(math.isfinite(v) and recorded[term]==v and (v==0 if term.endswith('_tns') else v>=0),
               scene+' '+term+' mismatch or violation')
    leaves=list(csv.DictReader(leaf_csv.splitlines()))
    needed(len(leaves)==len({r['pin'] for r in leaves})==26 and
           all(r['scene']==scene and r['pass_screen']=='True' for r in leaves),scene+' receiver qualification')

def verify(files, content, obj):
    timing='reports/timing/'
    check_frozen(content(timing+'replay-frozen.sha256'),files)
    iso=timing+'isolated/'
    index=obj(iso+'index.json')
    needed(index['frame_sdc_sha256']==files['sdc/frame_timing.sdc'],'Isolated SDC')
    needed(index['combined_spef_sha256']==obj(timing+'replay-inputs.json')['combined_spef_sha256'],'Joined SPEF')
    for scene in ('TT','SS','FF'):
        prefix=iso+'check50'+scene.lower()
        check_run(scene,content(prefix+'.log'),index['scenes'][scene],content(prefix+'-leaf-qualification.csv'))
        for kind in ('max-violators','min-violators','electrical','extra','max-paths','min-paths','check','skew'):
            report=content(prefix+'-'+scene+'-'+kind+'.rpt')
            needed('(VIOLATED)' not in report and (not kind.endswith('paths') or 'slack (MET)' in report),
                   scene+' independent '+kind+' check')
    print('OK  25 frozen timing inputs and TT, SS, FF in separate processes')
