"""Build a one-net DEF overlay from the stage-15 wire."""
import sys
from pathlib import Path
from collections import Counter
folder=Path(sys.argv[1])
with (folder/'before.def').open() as f:
    header=[next(f) for _ in range(5)]
    for line in f:
        if line.lstrip().startswith('- net11538 '):
            rows=[line]
            break
    else:
        raise SystemExit("Missing target net")
    for line in f:
        rows.append(line)
        if ';' in line:
            break
remove={
    'NEW met1 ( 1252350 734910 ) ( * 735250 )',
    'NEW li1 ( 1252350 735250 ) L1M1_PR_MR',
}
assert Counter(line.strip() for line in rows if line.strip() in remove)==Counter(remove)
via='NEW li1 ( 1252350 734965 ) L1M1_PR_MR'
assert not any(line.strip()==via for line in rows)
merged=[]
for line in rows:
    if line.strip()=='NEW li1 ( 1252350 735250 ) L1M1_PR_MR':
        merged.append('      NEW met1 ( 1252350 734910 ) ( * 734965 )\n')
        merged.append('      NEW li1 ( 1252350 734965 ) ( * 735250 )\n')
        merged.append('      '+via+'\n')
    elif line.strip() not in remove:
        merged.append(line)
assert ';' in merged[-1]
(folder/'net11538-v4.def').write_text(''.join(header)+'NETS 1 ;\n'+''.join(merged)+'END NETS\nEND DESIGN\n', newline='\n')
