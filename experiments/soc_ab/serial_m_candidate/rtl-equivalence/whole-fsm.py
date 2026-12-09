"""Build a one-step miter preserving every real connection around all 32 FSMs."""
import os,json,math,sys,gzip,shutil,subprocess
from pathlib import Path
from check_helpers import read_tables,chunks
root=Path(sys.argv[1]); w=Path(os.environ['MORPH_LEC_WORK']); out=w/'full-fsm'
out.mkdir(exist_ok=True); os.chdir(out)
both=[json.loads((w/f'fsm-rtl-{side}.json').read_text())['modules']['morphcore_soc'] for side in ['before','after']]
tables=[read_tables(w/f'fsm-{side}.dump') for side in ['before','after']]
seq=lambda c: c['type'] in ('$dff','$adff','$dlatch')
seqs=[{k:c for k,c in m['cells'].items() if seq(c)} for m in both]
unchanged=set(seqs[0]) & set(seqs[1])
assert len(unchanged)==729
assert set(tables[0])==set(tables[1]) and len(tables[0])==32
for k in unchanged:
    b,a=(s[k] for s in seqs); assert b['type']==a['type'] and b['parameters']==a['parameters']
origmem=both[0]['memories'];assert origmem==both[1]['memories']
sides=['gold','gate']
for j,(side,m,st,table) in enumerate(zip(sides,both,seqs,tables)):
    ports=m['ports']; cells=m['cells']; nets=m['netnames']; bits_high=1+max(bit for net in nets.values() for bit in net['bits'] if type(bit) is int)
    def reserve(n):
        global bits_high
        bits=list(range(bits_high,bits_high+n)); bits_high+=n; return bits
    def addport(k,d,bits):
        assert k not in ports;ports[k]={'direction':d,'bits':bits}
    def samepins(k,c,exclude=set()):
        for pin,d in c['port_directions'].items():
            if pin in exclude: continue
            vec=c['connections'][pin]
            # Constant port pieces are compared as constants; remove literal bits only when identical.
            oc=both[1-j]['cells'].get(k)
            if oc is not None and oc.get('connections',{}).get(pin)==vec and all(type(t) is str for t in vec): continue
            addport(k+'.'+pin,'input' if d=='output' else 'output',vec)
    shapes=[]
    dropped=set()
    for k in sorted(unchanged):
        c=cells[k]; samepins(k,c)
        dropped.add(k)
    byq={tuple(c['connections']['Q']):k for k,c in st.items() if k not in unchanged}
    defined=set()
    for idx,name in enumerate(sorted(table)):
        par,pin=table[name]; n=int(par['STATE_NUM']); width=int(par['STATE_BITS'])
        codes=[int(t.replace('-','0'),2) for t in chunks(par['STATE_TABLE'],n,width)]
        q=nets[name]['bits']; key=byq[tuple(q)]; c=cells[key]; con=c['connections']; defined.add(key); dropped.add(key)
        for pin0 in ('CLK','ARST'):
            if pin0 in con:addport(f'fsm{idx}_{pin0}','output',con[pin0])
        if c['type']=='$adff':
            assert int(c['parameters']['ARST_VALUE'],2)==codes[int(par['STATE_RST'])]
            assert int(c['parameters']['ARST_POLARITY'],2)==int(par['ARST_POLARITY'].split("'")[-1],2)
        assert int(c['parameters']['CLK_POLARITY'],2)==int(par['CLK_POLARITY'].split("'")[-1],2)
        ibits=(n-1).bit_length()
        ordinal=reserve(ibits); match=reserve(n)
        addport(f'fsm{idx}_ordinal','input',ordinal); addport(f'fsm{idx}_next','output',match)
        typ=f'fsm_shape_{idx}'
        shapes.append(f'module {typ}(input [{ibits-1}:0] idx, input [{width-1}:0] d, output reg [{width-1}:0] q, output [{n-1}:0] match);')
        shapes.append('always @* case(idx)')
        for ii,co in enumerate(codes): shapes.append(f"{ibits}'d{ii}: q={width}'d{co};")
        shapes.append(f"default: q={width}'d{codes[0]}; endcase")
        for ii,co in enumerate(codes):shapes.append(f"assign match[{ii}]=(d == {width}'d{co});")
        shapes.append('endmodule')
        cells[f'proof_fsm_{idx}']={'hide_name':0,'type':typ,'parameters':{},'attributes':{},'port_directions':{'idx':'input','d':'input','q':'output','match':'output'},'connections':{'idx':ordinal,'d':con['D'],'q':q,'match':match}}
    assert defined==set(byq.values())
    for k,c in list(cells.items()):
        if c['type'].startswith('$mem') or c['type']=='sram22_256x32m4w8':
            # Mirror all memory pin vectors, observing inputs and assuming common read data.
            oc=both[1-j]['cells'].get(k)
            if oc: assert oc['type']==c['type'] and oc['parameters']==c['parameters']
            samepins(k,c); dropped.add(k)
    # Deleting later would prevent direct comparison of constant reference pins on the second side.
    clean={**m,'cells':{k:c for k,c in cells.items() if k not in dropped and c['type']!='$scopeinfo'},'memories':{}}
    (out/f'{side}.input.json').write_text(json.dumps({'modules':{'morphcore_soc':clean}}))
    (out/f'{side}.v').write_text('\n'.join(shapes))
    script=f'''read_json {side}.input.json
read_verilog {side}.v
hierarchy -check -top morphcore_soc
proc
flatten -noscopeinfo
opt -full
memory_map
opt -full
techmap
opt -fast
setundef -zero
check -assert
aigmap
opt_clean
write_json {side}.aig.json
'''
    (out/f'{side}.ys').write_text(script)

# Children get the entire resident-memory budget after releasing the design JSONs.
import gc,ctypes
for key in ('both','tables','seqs','m','st','cells','table','clean','nets','ports','b','a','c','oc'):
    globals().pop(key,None)
gc.collect(); ctypes.CDLL(None).malloc_trim(0)
for side in sides:
    subprocess.run(['yosys','-Q','-T','-ql',f'{side}.log',f'{side}.ys'],check=True,stdout=subprocess.DEVNULL)
    with open(f'{side}.aig.json','rb') as inp, gzip.open(f'{side}.json.gz','wb',compresslevel=1) as dest:shutil.copyfileobj(inp,dest)
    Path(f'{side}.aig.json').unlink()
print('Pre/post FSM design: 729 unchanged word registers, 32 re-encoded state registers, 13 hard SRAMs, 3 inferred memory arrays. Both circuits normalize current-state index and compare next state, ordinary register data/controls, memory IO, primary outputs.',flush=True)
# Keep native BLIF paths private, so other simultaneous comparisons can use their own scratch space.
base=(root/'physical/soc_sky130hd/aig-cec.py').read_text()
base=base.replace('"/tmp/"',repr(str(out)+'/')).replace('/tmp/gold.blif',str(out/'gold.blif')).replace('/tmp/gate.blif',str(out/'gate.blif'))
(out/'cec-local.py').write_text(base)
subprocess.run([sys.executable,str(out/'cec-local.py'),str(out),'morphcore_soc'],check=True)
