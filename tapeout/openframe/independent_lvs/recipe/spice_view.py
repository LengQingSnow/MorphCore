"""Export an LVS-derived CVC input. No RC, power or timing simulation inference.
Every device comes from the mask-derived tuples, every inter-cell net from
the KLayout hierarchy. The ODB export identifies instances and pin names only.
"""
import sys,gzip,json,hashlib,io,re
from pathlib import Path
from collections import defaultdict,Counter
from graphs import RAM,HD,DIO,RES,libraries,readlayout
from boundaries import (linkage,placement,instance_links,readjson,SUPPLY_TERMINALS,
                        check,group,sha,FRAME,CORE,ident,EDGES)
def cvc_ports(external):
    # 887 independently named pins, 913 landings. Repeated boundary shapes
    # of an unused carrier supply stay separate: no phantom short resistors.
    labels=defaultdict(list)
    for name,n in external:
        if n not in labels[name]:
            labels[name].append(n)
    by_id=defaultdict(list)
    leftover=[]
    for a,ids in sorted(labels.items()):
        check(len(ids)==1 or a in EDGES,'split user net',a,ids)
        by_id[ids[0]].append(a)
        for j in ids[1:]:leftover.append((a,j))
    primary={};aliases=[]
    for n,names in sorted(by_id.items()):
        names.sort(key=lambda t:(not t.startswith('gpio_loopback_'),t))
        primary[n]=names[0]
        for b in names[1:]:aliases.append((names[0],b))
    check(len(labels)==887 and len(aliases)==563 and len(leftover)==22,'interface classes',
          len(labels),len(aliases),len(leftover))
    check(not set(primary)&{i for _,i in leftover},'unused edge islands merged')
    return sorted(labels),primary,aliases,leftover
def dev_line(i,row,names):
    model,x,y,*ids=row
    # Device dimensions are in nm. Diode area is nm^2 and perimeter is nm.
    args=('area=%.12g perim=%.12g'%(x*1e-18,y*1e-9) if model==DIO
          else 'w=%.3fu l=%.3fu'%(x/1000,y/1000))
    check(all(re.fullmatch(r'[\w.$\[\]]+',str(q)) for q in ids),'node format')
    return 'X%d '%i+' '.join(names.get(j,'n'+str(j)) for j in ids)+' sky130_fd_pr__'+model+' '+args
def cvc_export(p,intent,z,m,pr,checks,dest):
    expected=readjson(checks/'partition.json')
    gate=readjson(checks/'compare/leaf-compare.json')
    check(expected['passed'] and expected['gds']==sha(p/'gds'/(FRAME+'.gds')))
    for fp in [z/'nodes.tsv.gz',z/'cells.tsv.gz',z/'hierarchy.json',pr/'bulk.json',pr/'core-contacts.json',pr/'landings.json',pr/'bridges.json']:
        check(sha(fp)==expected['physical_input_sha256'][fp.name],fp)
    h,top,core,bodies,external,nets,tags,local,frame_cells=linkage(z,pr,p,intent)
    check(len(gate['results'])==246 and all(q['klayout_match'] and q['net_bijection'] for q in gate['results'].values()))
    graph=readlayout(z,m)
    lib=libraries(p,p/'independent_lvs/reference/sky130_fd_sc_hd.spice')
    pins={t:list(lib[t][0]) for t in graph}
    pins[CORE]=sorted(core.forward)
    pins[FRAME],topids,aliases,unused=cvc_ports(external)
    names={CORE:core.reverse,FRAME:topids}
    for cell in SUPPLY_TERMINALS:
        pins[cell]=['bridge-'+str(j) for j in sorted(nets[cell])]
    check(set(graph)==set(gate['results'])==set(local),'master coverage')
    indexed=placement(z)
    report=dict(gds=expected['gds'],top=FRAME,subcircuits={},port_aliases=aliases,
                unused_edge_label_repetitions=unused,top_unused_short_models=0)
    mult=Counter()
    path=dest/(FRAME+'.gds.spice.gz')
    with path.open('wb') as target,gzip.GzipFile(filename='',fileobj=target,mode='wb',mtime=0,compresslevel=5) as stream,io.TextIOWrapper(stream,encoding='ascii',newline='\n') as out:
        def line(text):out.write(text+'\n')
        line('* MorphCore SKY130A OpenFrame. KLayout extracted hierarchy. CVC connectivity view.')
        line('* GDS SHA256 '+expected['gds'])
        for name in sorted(graph):
            names_by_pin,rows=graph[name]
            check(names_by_pin.keys()==set(pins[name]) and len(rows)==gate['results'][name]['devices'],name)
            node_labels={n:label for label,n in names_by_pin.items()}
            line('.subckt '+name+' '+' '.join(pins[name]))
            for i,row in enumerate(rows,1):line(dev_line(i,row,node_labels))
            line('.ends '+name)
            report['subcircuits'][name]=dict(devices=len(rows),ports=len(pins[name]))
        for name in sorted(SUPPLY_TERMINALS):
            line('.subckt '+name+' '+' '.join(pins[name]))
            line('* Passive bridge. Conductive paths are represented by parent net identity.')
            line('.ends '+name)
        for parent in (CORE,FRAME):
            line('.subckt '+parent+' '+' '.join(pins[parent]))
            declared=names[parent]
            if parent==FRAME:
                for a,cid in unused:line('* Additional device-free landing of '+a+' cluster '+str(cid))
                for i,(a,b) in enumerate(aliases,1):
                    line('Ralias%d %s %s 0.000000'%(i,a,b))
            count=nc=0
            for r,gl_pins in group(intent/(parent+'.expected.gz')):
                if gl_pins is None:continue
                _,typ,o,x,y=r
                key=(typ,o,int(x),int(y))
                actual=instance_links(key,indexed[parent].pop(key),tags,local,bodies[parent])
                check(actual.keys()==set(pins[typ]),typ,key)
                args=[]
                for j,pin in enumerate(pins[typ]):
                    n=actual[pin]
                    if not n:
                        nc+=1;w='unused_%d_%d'%(count,j)
                    else:
                        w=declared.get(n,'n'+str(n))
                        if parent==FRAME:check(n not in {i for _,i in unused},'device on separate carrier-only label',typ,pin,n)
                    args.append(w)
                count+=1
                line('X%d '%count+' '.join(args)+' '+typ)
                if typ in graph:mult[typ]+=1
            check(not indexed[parent],parent)
            report['subcircuits'][parent]=dict(instances=count,isolated_terminals=nc,ports=len(pins[parent]))
            line('.ends '+parent)
        # This is a subcircuit library. The CVC CDL parser accepts .ends for each
        # definition but rejects a trailing simulation-deck .end directive.
    total=Counter()
    for kind,count in mult.items():
        for row in graph[kind][1]:
            term='resistor' if row[0]==RES else 'diode' if row[0]==DIO else 'mos'
            total[term]+=count
    report.update(expanded_devices=total,physical_instances=mult,
                  bytes=path.stat().st_size,sha256=sha(path),master_tuples=sha(m/'geometry-devices.tsv.gz'))
    (dest/'spice-index.json').write_text(json.dumps(report,indent=1,sort_keys=True)+'\n',encoding='utf8')
    print('CVC',path.name,'expanded',dict(total),'masters',len(mult),'SHA256',report['sha256'],flush=True)
if __name__=='__main__':cvc_export(*map(Path,sys.argv[1:8]))
