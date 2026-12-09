"""Build a one-net DEF overlay from the stage-15 wire."""
import sys
from pathlib import Path
from collections import Counter
folder=Path(sys.argv[1])
with (folder/'before.def').open() as f:
    header=[next(f) for _ in range(5)]
    for line in f:
        if line.lstrip().startswith('- net14100 '):
            rows=[line]
            break
    else:
        raise SystemExit("Missing target net")
    for line in f:
        rows.append(line)
        if ';' in line:
            break
remove={
    'NEW met1 ( 1250870 735250 ) ( 1251935 * )',
    'NEW met1 ( 1251935 735250 ) ( * 735590 )',
    'NEW met1 ( 1251935 735590 ) ( 1252070 * )',
    'NEW met1 ( 1252070 735590 ) ( * 735600 )',
    'NEW met1 ( 1252070 735600 ) ( 1252350 * )',
    'NEW met1 ( 1252350 735590 ) ( * 735600 )',
    'NEW met1 ( 1252350 735590 ) ( 1252810 * )',
    'NEW met1 ( 1252810 735590 ) ( * 735840 )',
    'NEW met1 ( 1252810 735840 ) ( 1253210 * )',
    'NEW met1 ( 1253210 735840 ) ( * 735930 )',
    'NEW met1 ( 1253210 735930 ) ( 1254190 * )',
    'NEW met2 ( 1254190 735930 ) ( * 737460 )',
    'NEW met1 ( 1254190 735930 ) M1M2_PR',
}
assert Counter(line.strip() for line in rows if line.strip() in remove)==Counter(remove)
via='NEW met1 ( 1252810 735250 ) M1M2_PR'
assert not any(line.strip()==via for line in rows)
merged=[]
for line in rows:
    if line.strip()=='NEW met1 ( 1254190 735930 ) M1M2_PR':
        merged.append('      '+via+'\n')
    elif line.strip()=='NEW met1 ( 1250870 735250 ) ( 1251935 * )':
        merged.append('      NEW met1 ( 1250870 735250 ) ( 1252810 * )\n')
    elif line.strip() not in remove:
        merged.append(line)
assert ';' in merged[-1]
(folder/'net14100-v2.def').write_text(''.join(header)+'NETS 1 ;\n'+''.join(merged)+'END NETS\nEND DESIGN\n', newline='\n')
