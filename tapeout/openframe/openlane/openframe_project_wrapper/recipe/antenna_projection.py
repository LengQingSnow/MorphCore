"""Diagnostic gate and diffusion area projection for the isolated shell.

The OpenFrame pad array is not part of the user wrapper. This check includes no
benefit from pad diffusion and excludes internal macro metal. It is not full-chip
antenna signoff. The original integration LEF and delivery LEF remain unchanged.
"""
from pathlib import Path
import os,re,json
from collections import Counter
pd=Path('/OpenROAD-flow-scripts/flow/platforms/sky130hd')
tech=(pd/'lef/sky130_fd_sc_hd_merged.lef').read_text()
defp=Path(os.getenv('CORE_DIR','/t/baseline'))/'6_final.def'
meta=json.loads(Path('routing.json').read_text())
interest=set(meta['macro_ports'].values())-{'VDD','VSS'}
instances={}
pairs={}
with defp.open() as f:
    for line in f:
        if line.startswith('COMPONENTS '):break
    for line in f:
        if line.startswith('END COMPONENTS'):break
        if line.startswith('    - '):
            _,name,master,*rest=line.split()
            instances[name]=master
    for line in f:
        if line.startswith('NETS '):break
    for line in f:
        if line.startswith('END NETS'):break
        if line.startswith('    - ') and line.split()[1] in interest:
            item=line.split()[1]
            while '+ USE ' not in line and ';' not in line:line+=next(f)
            pairs[item]=[(instances[i],pin) for i,pin in re.findall(r'\( (\S+) (\S+) \)',line.split('+')[0]) if i!='PIN']
assert set(pairs)==interest
data={}
lef=Path('morphcore_soc.lef').read_text()
for pin,terms in sorted(pairs.items()):
    gate=diff=0
    for master,port in terms:
        desc=tech.split('MACRO '+master+'\n')[1].split('END '+master+'\n')[0]
        rec=desc.split('  PIN '+port+'\n')[1].split('  END '+port+'\n')[0]
        gate+=sum(map(float,re.findall(r'ANTENNAGATEAREA\s+([.\d]+)',rec)))
        diff+=sum(map(float,re.findall(r'ANTENNADIFFAREA\s+([.\d]+)',rec)))
    add=''
    if gate:add+=f'    ANTENNAGATEAREA {gate:.6f} ;\n'
    if diff:add+=f'    ANTENNADIFFAREA {diff:.6f} ;\n'
    assert add,(pin,terms)
    tag=f'  PIN {pin}\n'
    lef=lef.replace(tag,tag+add)
    data[pin]={'gate_um2':gate,'diff_um2':diff,'cells':terms}
Path('antenna_debug.lef').write_text(lef)
Path('antenna_pin_areas.json').write_text(json.dumps(data,indent=2)+'\n')
print('Diagnostic terminal area view',len(data),'ports')
