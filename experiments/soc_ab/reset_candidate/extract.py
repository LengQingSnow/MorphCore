"""Walk backward from the actual output register enable, stopping at flop outputs or input ports."""
from collections import defaultdict
from pathlib import Path
import json,sys
top=json.loads(Path(sys.argv[1]).read_text())['modules']['morphcore_sram_mmio']
v=sys.argv[2]
nets=top['netnames']
names=defaultdict(list)
driven={}
for n,s in nets.items():
    for b in s['bits']:
        if isinstance(b,int) and len(s['bits'])==1 and not n.startswith('$'): names[b].append(n)
for c in top['cells'].values():
    for p,d in c['port_directions'].items():
        if d=='output':
            for b in c['connections'][p]: driven[b]=c
all_bits=set(nets['result_q']['bits'])
result=[c for c in top['cells'].values() if 'ff' in c['type'] and set(c['connections']['Q']) & all_bits]
assert result
ens={b for c in result for b in c['connections']['EN']}
seen=set()
leaves={}
gates=[]
def walk(b):
    if not isinstance(b,int) or b in seen:return
    seen.add(b)
    c=driven.get(b)
    if c is None or 'ff' in c['type']:
        leaves[str(b)]=names[b]
    else:
        gates.append(c['type'])
        for p,d in c['port_directions'].items():
            if d=='input':
                for x in c['connections'][p]:walk(x)
for en in ens:walk(en)
reset=top['ports']['rst_n']['bits'][0]
assert (reset in seen)==(v=='baseline')
if v=='candidate':
    assert len(leaves)==2
    assert any('busy_q' in aliases for aliases in leaves.values())
    assert any('u_npu.core_out_valid' in aliases for aliases in leaves.values())
print(json.dumps(dict(version=v,payload_logical_bits=len(nets['result_q']['bits']),unique_capture_enables=len(ens),
     enable_has_unregistered_reset=(reset in seen),gate_types_from_enable_to_leaves=gates,
     register_or_input_sources=leaves),indent=2))
