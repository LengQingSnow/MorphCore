"""Join actual core receiving nets to the wrapper routes for an isolated antenna check.
Keep pin-connected core wires, NDRs, placed endpoint cells, sleeve route and reset buffer.
The selected net list is diagnostic only; no alterations to the routed deliverables.
"""
import os,json,re
from pathlib import Path
top='openframe_project_wrapper'
core=Path(os.getenv('CORE_DIR','/t/baseline'))/'6_final.def'
shell=Path(top+'.def').read_text()
meta=json.loads(Path('routing.json').read_text())
_,dx,dy=meta['components']['mprj']
def relocate(text):
    # RECT patch offsets are relative, and are left unmodified.
    return re.sub(r'\( (\d+|\*) (\d+|\*)( \d+)? \)',
                  lambda m:'( '+(str(dx+int(m[1])) if m[1]!='*' else '*')+' '+
                           (str(dy+int(m[2])) if m[2]!='*' else '*')+(m[3] or '')+' )',text)
want={n:p for n,p in meta['macro_ports'].items() if n.startswith('gpio_in[') or n=='rst_buf_n'}
assert len(want)==11
inputs=[n for n in want if n!='rst_buf_n']+['resetb_l']
cnets={}
instances={}
rules=[]
via_lines=[]
with core.open() as f:
    state=''
    for line in f:
        if line.startswith('NONDEFAULTRULES '):state='ndr'
        if line.startswith('VIAS '):state='via'
        if line.startswith('COMPONENTS '):state='components'
        if line.startswith('NETS '):state='nets'
        if state=='ndr':rules.append(line)
        if state=='via':via_lines.append(line)
        if line.startswith('END '):state=''
        if state=='components' and line.startswith('    - '):
            instances[line.split()[1]]=line
        elif state=='nets' and line.startswith('    - ') and line.split()[1] in want.values():
            port=line.split()[1]
            while ';' not in line:line+=next(f)
            cnets[port]=line
assert set(cnets)==set(want.values())
sigs=shell.split('END SPECIALNETS')[1].split('END NETS')[0]
portlist=shell.split('END COMPONENTS')[1].split('END PINS')[0]
comps=shell.split('COMPONENTS 8 ;')[1].split('END COMPONENTS')[0]
def item(src,key):
    item=re.search(r'^\s*- '+re.escape(key)+r'\s[^;]+;',src,re.M)
    assert item is not None,key
    return item[0].strip()
placed={'u_resetbuf':item(comps,'u_resetbuf')}
lines=[]
for n,port in want.items():
    left=item(sigs,n).replace(f'( mprj {port} )','').rstrip(' ;')
    head,wire=cnets[port].split('+ ROUTED',1)
    assert f'( PIN {port} )' in head
    contacts=re.findall(r'\( (\S+) (\S+) \)',head)
    join=''
    for inst,pin in contacts:
        if inst=='PIN':continue
        placed[inst]=relocate(instances[inst].strip())
        join+=f'( {inst} {pin} ) '
    left=left.replace('+ USE SIGNAL',join+'+ USE SIGNAL')
    ndr=re.search(r'\+ NONDEFAULTRULE (\S+)',head)
    if ndr:left=left.replace('+ USE SIGNAL','+ USE CLOCK + NONDEFAULTRULE '+ndr[1])
    lines.append(left+'\n      NEW '+relocate(wire.strip()))
lines.append(item(sigs,'resetb_l'))
header=shell.split('VIAS ')[0].replace('DESIGN '+top,'DESIGN routed_input_paths')
result=[header,''.join(via_lines),''.join(rules),f'COMPONENTS {len(placed)} ;',*placed.values(),'END COMPONENTS',
        f'PINS {len(inputs)} ;',*[item(portlist,n) for n in inputs],'END PINS',
        f'NETS {len(lines)} ;',*lines,'END NETS','END DESIGN']
Path('antenna_joint.def').write_text('\n'.join(result)+'\n')
print('Joined wrapper and core at 11 actual inputs. Includes',len(placed),'placed cells including antenna diodes and the XRES buffer.')
