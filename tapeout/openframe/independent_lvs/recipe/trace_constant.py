"""Reconcile every constant output affected by the raw-poly control."""
import json
from pathlib import Path
from boundaries import check,HD,readjson,placement,group,CORE,local_names,sha,FRAME
def trace(r,control):
    z=r/'layout'
    g=r/'intents'
    h=readjson(z/'hierarchy.json')
    cs=h['circuits']
    lm=local_names(z)
    w=placement(z)[CORE]
    c=HD+'conb_1'
    srcs=control['affected']
    names={t['source'].rsplit('/',1)[0]:t for t in srcs}
    sinks={t['destination'].rsplit('/',1)[0]:t for t in srcs}
    targets=set(names)|set(sinks)
    check(len(names)==len(sinks)==10 and len(targets)==20,'constant fanout expectation')
    status={n['expected']:dict(source=n['source'],destination=n['destination']) for n in srcs}
    rails=set()
    for row,ports in group(g/(CORE+'.expected.gz')):
        if ports is None or row[0] not in targets:continue
        inst,m,o,x,y=row
        arr=w[(m,o,int(x),int(y))].split(',')
        def port(label):
            return int(next(val for pid,val in zip(h['cell_pin_order'][m],arr) if lm[m][cs[m]['pins'][str(pid)][1]]==label))
        if inst in names:
            pin='LO'
            check(m==c and port('LO')!=port('VGND') and ports['HI']=='' and
                  'HI' not in {v[0] for v in cs[m]['pins'].values()} and set(lm[m].values())=={'VPB','HI','LO','VPWR','VGND'}
                  and port('LO')>0 and port('VPWR')!=port('VGND'),inst)
            check(ports[pin]==names[inst]['expected'],inst)
            status[ports[pin]]['LO']=port(pin)
            rails.add((port('VGND'),port('VPWR')))
        else:
            pin=sinks[inst]['destination'].rsplit('/',1)[1]
            check(ports[pin]==sinks[inst]['expected'],inst)
            status[ports[pin]]['receiver']=port(pin)
    check(len(status)==10 and all(v['LO']==v['receiver'] for v in status.values())
          and len(set(v['LO'] for v in status.values()))==10 and len(rails)==1,'separation')
    gnd,pwr=next(iter(rails))
    check(lm[CORE][gnd]=='VSS' and lm[CORE][pwr]=='VDD','constant supplies')
    check(all(v['LO'] not in (gnd,pwr) for v in status.values()),'data short')
    return dict(checked=len(status),signals=status,ground=gnd,power=pwr)
if __name__=='__main__':
    d=Path(__file__).resolve().parents[2]/'reports/klayout'
    check(trace(d,readjson(d/'faults/unsegmented-poly.json'))==readjson(d/'constant-outputs.json'),'net tracer result')
    print('PASS 10 constant nets, 10 distinct receiving clusters, isolated from both rails.')

