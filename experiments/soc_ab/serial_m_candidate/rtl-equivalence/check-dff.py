"""Compare the actual whole-chip edge and between-edge state relations to Liberty."""
from pathlib import Path
import collections
import json
import hashlib
import gzip
import os
import re
import shutil
import subprocess
import sys
import inventory

work=Path('/work/dff-proof')
work.mkdir(exist_ok=True)
os.chdir(work)
phys=Path('/project/physical/soc_sky130hd')
def run_ys(name,cmd):
    Path(name+'.ys').write_text(cmd)
    with Path(name+'.err').open('w') as err:
        subprocess.run(['yosys','-Q','-T','-ql',name+'.log',name+'.ys'],stdout=err,stderr=err,check=True)
run_ys('gate-il','read_liberty -lib /libdata/sky130_fd_sc_hd__tt_025C_1v80.lib /libdata/sram22_256x32m4w8_tt_025C_1v80.lib\nread_verilog /work/exact/reference.v\nhierarchy -check -top morphcore_soc\nproc\nwrite_rtlil gate.il\n')
assert inventory.gold.keys()==inventory.gate.keys()
names=sorted(inventory.gold); ids={n:i for i,n in enumerate(names)}
lib=Path('/libdata/sky130_fd_sc_hd__tt_025C_1v80.lib').read_text()
libdefs={}
for cell in sorted(set(inventory.gate.values())):
    body=lib.split('    cell ("'+cell+'") {',1)[1].split('\n    }',1)[0]
    stanza=re.findall(r'^        (ff|latch) \("IQ","IQ_N"\) \{(.*?)^        \}',body,re.M|re.S)
    assert len(stanza)==1
    kind,sig=stanza[0]
    fields=dict(re.findall(r'\s+(\w+) : "([^"]+)";',sig))
    assert re.search(r'pin \("Q"\).*?function : "IQ";', body,re.S)
    pins=set(re.findall(r'^        pin \("(\w+)"\) \{',body,re.M)) - {'Q'}
    def func(expr):
        assert re.fullmatch(r'[A-Z_0-9!&|() ]+',expr)
        for token in re.findall(r'[A-Z_][A-Z_0-9]*',expr):
            assert token in pins or token=='IQ'
        return expr.replace('IQ','current').replace('!','~')
    if kind=='ff':
        clock=func(fields['clocked_on']); data=func(fields['next_state']); held='current'
        for prop,val in [('clear',"1'b0"),('preset',"1'b1")]:
            if prop in fields:
                data=f"({func(fields[prop])} ? {val} : {data})"; held=f"({func(fields[prop])} ? {val} : {held})"
        assert set(fields)<={'clear','preset','clocked_on','next_state'}
    else:
        assert set(fields)=={'data_in','enable'}
        clock="1'b0"; data=f"({func(fields['enable'])} ? {func(fields['data_in'])} : current)"; held=data
    libdefs[cell]=(pins,clock,data,held)

def generic_model(kind):
    code=kind[2:-1]
    family,arg=code.split('_')
    def cond(pin,pol):return pin if pol=='P' else '~'+pin
    def mux(pin,pol,yes,no): return f"({cond(pin,pol)} ? {yes} : {no})"
    if family=='DLATCH':
        d=mux('E',arg[0],'D','current')
        return {'E','D'},"1'b0",d,d
    assert family in {'DFF','DFFE','SDFF','SDFFE','SDFFCE'}
    pins={'C','D'}; clk=cond('C',arg[0]); dat='D'; hold='current'
    enabled='E' in family
    if enabled: pins.add('E')
    hasreset=len(arg)>(2 if enabled else 1)
    if hasreset:
        pins.add('R'); assert arg[2] in '01'; rstval="1'b"+arg[2]
    if family=='SDFFCE':
        dat=mux('E',arg[-1],mux('R',arg[1],rstval,'D'),'current')
    else:
        if enabled: dat=mux('E',arg[-1],'D','current')
        if hasreset:
            dat=mux('R',arg[1],rstval,dat)
            if not family.startswith('S'): hold=mux('R',arg[1],rstval,'current')
    return pins,clk,dat,hold

def normalize(side, source, inventory_by_name):
    raw=Path(source).read_text()
    start=raw.index('module \\morphcore_soc\n')
    stop=raw.index('\nend\n',start)
    block=raw[start:stop]
    last=max(int(i) for i in re.findall(r'^  wire [^\n]*?(?:input|output|inout) (\d+) ',block,re.M))
    lines=[f'  wire width {len(names)} {di} {last+i} \\formal_{port}'
           for i,(di,port) in enumerate([('input','current'),('output','clock'),('output','edge'),('output','between')],1)]
    models={};seen=set()
    def one(m):
        ty,name,attrs=m.groups(); n=name.lstrip('\\')
        if n not in ids:return m[0]
        ty=ty.lstrip('\\')
        assert ty==inventory_by_name[n]
        num=ids[n]; seen.add(n)
        wiring=dict(re.findall(r'^    connect \\(\w+) (.+)$',attrs,re.M))
        pins,clk,edge,between=generic_model(ty) if side=='gold' else libdefs[ty]
        assert set(wiring)==pins|{'Q'},(ty,wiring,pins)
        modname='shape_'+re.sub(r'\W','_',ty)
        inports=sorted(pins)
        if modname not in models:
            models[modname]=f"module {modname}(input {','.join(inports+['current'])}, output clock_o,edge_o,between_o);\nassign clock_o={clk};\nassign edge_o={edge};\nassign between_o={between};\nendmodule\n"
        result=[f'  connect {wiring["Q"]} \\formal_current [{num}]', f'  cell \\{modname} {name}']
        result.extend('    connect \\'+p+' '+wiring[p] for p in inports)
        result.extend([f'    connect \\current \\formal_current [{num}]',f'    connect \\clock_o \\formal_clock [{num}]',f'    connect \\edge_o \\formal_edge [{num}]',f'    connect \\between_o \\formal_between [{num}]','  end'])
        return '\n'.join(result[1:]+[result[0]])
    startline='module \\morphcore_soc\n'
    block=re.sub(r'^  cell (\S+) (\S+)\n(.*?)^  end$',one,block,flags=re.M|re.S)
    assert seen==set(names),(len(seen),len(names))
    block=block.replace(startline,startline+'\n'.join(lines)+'\n',1)
    Path(side+'.il').write_text(raw[:start]+block+raw[stop:])
    Path(side+'-shapes.v').write_text(''.join(models.values()))
    run_ys(side, f"""read_rtlil {side}.il
read_verilog {side}-shapes.v
hierarchy -check -top morphcore_soc
select -assert-count 13 morphcore_soc/t:sram22_256x32m4w8
expose -evert morphcore_soc/t:sram22_256x32m4w8
proc
flatten -noscopeinfo
rename -hide morphcore_soc/w:*
opt -full
techmap
opt -fast
aigmap
opt_clean
check -assert
write_json {side}.json
""")
    with Path(side+'.json').open('rb') as inf,gzip.open(side+'.json.gz','wb',compresslevel=1) as outf: shutil.copyfileobj(inf,outf)
    Path(side+'.json').unlink()
normalize('gold','/work/exact/before-dff.il',inventory.gold)
normalize('gate','gate.il',inventory.gate)
kinds=collections.Counter(zip((inventory.gold[n] for n in names),(inventory.gate[n] for n in names)))
for (src,dst),c in sorted(kinds.items()): print(src,dst,c)
proc=subprocess.run([sys.executable,str(phys/'aig-cec.py'),'.','morphcore_soc'],capture_output=True,text=True)
print(proc.stdout,flush=True)
if proc.returncode: print(proc.stderr);sys.exit(proc.returncode)
print('PASS',len(names),'matched storage instances, all current states and external inputs, clock/edge/between-edge relations, all 13 SRAM interfaces and SoC outputs')
