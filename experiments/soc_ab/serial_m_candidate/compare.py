"""Compare real UART golden data and performance counters of the two preserved configurations."""
import json
import re
import sys
from pathlib import Path

here = Path(__file__).resolve().parent
root = here.parents[2]
sys.path.insert(0,str(root/'experiments/soc_system'))
from check_inference import CASES, compare, COUNTERS
old = root/'experiments/soc_timing/variants/prefetch/simulation'
new = here/'simulation'
rows=[]
for name in CASES:
    a,b = (compare(name,d/name) for d in (old,new))
    assert a['frame_sha256']==b['frame_sha256']
    rows.append({'case':name,'fast_cycles':a['cycles_reset_to_last_uart'],
                 'slow_cycles':b['cycles_reset_to_last_uart'],
                 'delta_cycles':b['cycles_reset_to_last_uart']-a['cycles_reset_to_last_uart'],
                 'counter_delta':{k:b[k]-a[k] for k in COUNTERS},
                 'uart_bytes_equal':a['uart_sha256']==b['uart_sha256']})
print('frame whole-system cycles (slow minus fast)')
for r in rows:
    print(r['case'],r['fast_cycles'],r['slow_cycles'],r['delta_cycles'],r['counter_delta'])
print('PASS',len(rows),'frames checked against golden for both designs')
(new/'vs-fast.json').write_text(json.dumps(rows,indent=2)+'\n')
