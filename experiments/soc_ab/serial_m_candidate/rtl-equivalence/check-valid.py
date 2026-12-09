"""Check that the one-step mapping preserves the legal-state relation for the next step."""
import json,gzip,subprocess,sys
from pathlib import Path
base=Path(sys.argv[1])/'full-fsm'
with gzip.open(base/'port-map.json.gz','rt') as f: out=json.load(f)['output']
families={f'fsm{i}_next':[] for i in range(32)}
for pos,(name,bit) in enumerate(out):
    if name in families: families[name].append(f'o{pos}')
assert len(families)==32 and sum(map(len,families.values()))==147
with (base/'gate.blif').open() as f:
    title=f.readline(); inputs=f.readline(); assert inputs.startswith('.inputs ')
    assert f.readline().startswith('.outputs ')
    body=f.read()
assert body.endswith('.end\n')
sigs=' '.join(f'valid{i}' for i in range(32)); outs='.outputs '+sigs+'\n'
def emit(negative):
    gates=[]; reference=[]
    for i,labels in enumerate(families.values()):
        # The negative control asks that two mutually exclusive next-state indicators both be true.
        gates.append('.names '+' '.join(labels)+f' valid{i}\n')
        if negative and i==0:
            gates.append('11'+'-'*(len(labels)-2)+' 1\n')
        else:
            gates.extend('-'*j+'1'+'-'*(len(labels)-j-1)+' 1\n' for j in range(len(labels)))
        reference.append(f'.names valid{i}\n1\n')
    pre=title+inputs+outs
    (base/'valid-gold.blif').write_text(pre+''.join(reference)+'.end\n')
    (base/'valid-gate.blif').write_text(pre+body[:-5]+''.join(gates)+'.end\n')
    proc=subprocess.run(['yosys-abc','-c',f'cec -T 120 {base}/valid-gold.blif {base}/valid-gate.blif'],capture_output=True,text=True)
    print('Mutation' if negative else 'Inductiveness','\n'.join(line for line in proc.stdout.splitlines() if line.startswith(('Networks', 'Output valid', 'Verification failed'))),flush=True)
    if negative: assert 'NOT EQUIVALENT' in proc.stdout.upper()
    else: assert proc.returncode==0 and 'Networks are equivalent.' in proc.stdout
emit(False)
emit(True)
