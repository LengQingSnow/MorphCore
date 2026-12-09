"""Compare every mask layer after serialization, and every external text label."""
from collections import Counter
from pathlib import Path
import json
import pya
def load(path):
    layout=pya.Layout()
    layout.read(path)
    return layout,layout.top_cell()
old,o=load(hier)
new,n=load(flat)
assert old.dbu==new.dbu and o.name==n.name
def layers(l):
    return {(l.get_info(i).layer,l.get_info(i).datatype):i for i in l.layer_indices()}
a,b=layers(old),layers(new)
report=[]
for pair in sorted(a.keys()|b.keys()):
    ra=pya.Region(o.begin_shapes_rec(a[pair])) if pair in a else pya.Region()
    rb=pya.Region(n.begin_shapes_rec(b[pair])) if pair in b else pya.Region()
    xor=ra^rb
    ta=Counter(str(s.text) for s in o.shapes(a[pair]).each() if s.is_text()) if pair in a else Counter()
    tb=Counter(str(s.text) for s in n.shapes(b[pair]).each() if s.is_text()) if pair in b else Counter()
    report.append(dict(layer=pair,expected_top_text=sum(ta.values()),actual_top_text=sum(tb.values()),
                       mismatched_top_text=sum((ta-tb).values())+sum((tb-ta).values()),xor_area_dbu2=xor.area()))
Path(output).write_text(json.dumps(report,indent=2)+"\n")
assert all(not (r["xor_area_dbu2"] or r["mismatched_top_text"]) for r in report)
print(f"PASS {len(report)} GDS layer/datatype pairs, zero mask XOR area; {sum(r['actual_top_text'] for r in report)} top labels reproduced")
