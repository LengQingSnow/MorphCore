#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
source "$here/native-env.sh"
# Recheck the compressed proof files before dropping the two WSL raw copies.
python3 - "$work/full-fsm" <<'PY'
import gzip
from hashlib import sha256
from pathlib import Path
import sys
def digest(stream):
    h=sha256()
    for b in iter(lambda:stream.read(1024*1024),b''):h.update(b)
    return h.digest()
for side in ('gold','gate'):
    d=Path(sys.argv[1]); raw=d/(side+'.aig.json'); compressed=d/(side+'.json.gz')
    if not raw.exists():continue
    with raw.open('rb') as a,gzip.open(compressed,'rb') as b:assert digest(a)==digest(b)
    raw.unlink();print('Removed duplicate raw AIG JSON:',raw.name)
PY
for s in "$here"/*.sh; do bash -n "$s"; done
python3 -B - "$here" <<'PY'
import ast,json,sys,re
from pathlib import Path
p=Path(sys.argv[1])
for f in p.glob('*.py'):ast.parse(f.read_text())
summary=json.loads((p/'results/proof-summary.json').read_text())
for check in summary['checks']:
    assert (p/'results'/check['log']).stat().st_size>0
for f in re.findall(r'\]\((results/[A-Za-z0-9.-]+)\)',(p/'README.md').read_text()):
    assert (p/f).is_file(),f
print('Verified Python/bash syntax, all proof-summary paths and README evidence links.')
PY
