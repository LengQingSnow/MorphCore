"""Pin the exact RTL override sources that produced each timing candidate."""
import hashlib
from pathlib import Path
import sys
here = Path(__file__).resolve().parent
dest = Path(sys.argv[1])
source = here/'rtl'
record = dest/'overrides.sha256'
archive = dest/'rtl'
def sha(data):
    return hashlib.sha256(data).hexdigest()

if record.exists():
    entries = [line.split(None, 1) for line in record.read_text().splitlines() if line]
else:
    entries = [(sha(f.read_bytes()), f.name) for f in sorted(source.glob('*.sv'))]
pending = []
for expected, raw_path in entries:
    name = Path(raw_path).name
    path = archive/name
    data = path.read_bytes() if path.exists() else (source/name).read_bytes()
    if sha(data) != expected and not path.exists():
        # The first reset experiment predates the subsequent enable guard.
        prior = data.replace(b'.ce(rst_ni && age_q',b'.ce(age_q').replace(b'.ce(rst_n && req_valid_q)',b'.ce(req_valid_q)')
        if sha(prior) == expected:
            data = prior
    if sha(data) != expected:
        raise SystemExit(f'{dest.name}: no verified RTL bytes for {name} ({expected})')
    pending.append((path, data))
archive.mkdir(parents=True, exist_ok=True)
for path,data in pending:
    if not path.exists():
        path.write_bytes(data)
if not record.exists():
    record.write_text(''.join(f'{sha(data)}  rtl/{path.name}\n' for path,data in pending))
if set(archive.glob('*.sv')) != {p for p,_ in pending}:
    raise SystemExit('Unexpected source in frozen override directory')
print(f'{dest.name}: verified {len(pending)} frozen RTL sources')
