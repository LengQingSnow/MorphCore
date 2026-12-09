"""Freeze the released sv2v output and replace only its two PE module definitions."""
import hashlib
import json
import re
import subprocess
from pathlib import Path
import sys

root = Path('/project')
cache = Path('/work')
out = Path('/out')
module_re = re.compile(r"^module (compute_brick|reconfigurable_pe_multicycle)\b[^\n]*.*?^endmodule\b", re.M|re.S)
def sha(data):
    return hashlib.sha256(data).hexdigest()
def parts(text):
    result = {m.group(1):m.group(0) for m in module_re.finditer(text)}
    if len(result) != 2:
        raise ValueError("expected exactly one compute_brick and one reconfigurable_pe_multicycle")
    return result
def norm(s):
    # sv2v numbers fresh genvar names across all modules in one translation unit.
    fresh = {}
    s = re.sub(r'\b_gv_[A-Za-z0-9_]+?_[0-9]+\b',lambda m: fresh.setdefault(m.group(),f'genvar{len(fresh)}'),s)
    return re.sub(r'\s+', '', s)
def strip_pair(text):
    return module_re.sub(lambda m: '/*PE:'+m.group(1)+'*/',text)

release = root/'experiments/soc_system/generated'
full = (release/'morphcore_soc.v').read_text()
source_manifest = json.loads((release/'sha256.json').read_text())
assert sha((release/'morphcore_soc.v').read_bytes()) == source_manifest['generated/morphcore_soc.v']
published_parts = parts(full)
pe_dir = root/'experiments/rtl_agent/sky130_pe_finish_20261129_123031/rtl'
manifest = {'release':source_manifest['generated/morphcore_soc.v'], 'firmware ELF':source_manifest['firmware ELF'],
            'identical common RTL':sha(strip_pair(full).encode())}
for variant in ['eval6','original']:
    src=pe_dir/(variant+'.sv')
    sv2v=subprocess.check_output(['sv2v','--top=reconfigurable_pe_multicycle','-DSYNTHESIS',str(src)],text=True)
    compiled=parts(sv2v)
    if variant=='eval6':
        for name in compiled:
            if norm(published_parts[name]) != norm(compiled[name]):
                raise ValueError('Published PE differs from archived optimized PE '+name)
        design=full
    else:
        design=module_re.sub(lambda m:compiled[m.group(1)],full)
    assert strip_pair(design) == strip_pair(full)
    directory=cache/variant
    directory.mkdir(parents=True,exist_ok=True)
    (directory/'morphcore_soc.v').write_text(design)
    manifest[variant]={'pe':sha(src.read_bytes()),'whole_soc':sha(design.encode())}
out.mkdir(exist_ok=True)
(out/'inputs.json').write_text(json.dumps(manifest,indent=2)+'\n')
print(json.dumps(manifest,indent=2))
