"""Tie the exact simulator inputs to the archived binaries and check the acceptance evidence."""
from pathlib import Path
import csv
import hashlib
import re
import sys
import tarfile

here=Path(__file__).resolve().parent
out=here/'results'
work=Path(sys.argv[1])
with (out/'manifest.tsv').open() as f:
    entries=list(csv.DictReader(f,delimiter='\t'))
isa=(out/'isa.log').read_text()
expected={'rv32ui':39,'rv32um':8,'rv32uc':1}
assert {tag:sum(r['case'].startswith(tag+'/') for r in entries) for tag in expected} == expected
assert sum(r['source']=='stage3.8-cached' for r in entries)==15
with tarfile.open(out/'test-binaries.tgz','r:gz') as tar:
    assert {m.name for m in tar.getmembers()} == {r['case']+'/test.bin' for r in entries}
    for row in entries:
        case=row['case']
        image=tar.extractfile(case+'/test.bin').read()
        assert len(image)==int(row['bytes']) and hashlib.sha256(image).hexdigest()==row['binary_sha256'], case
        actual_hex=(work/case/'test.hex').read_text().splitlines()
        words=b''.join(int(w,16).to_bytes(4,'little') for w in actual_hex)
        assert len(words)>=len(image) and image==words[:len(image)] and not any(words[len(image):]),case
        assert re.search(r'^'+re.escape(case)+r'\s+SIM_EXIT=0 cycles=\d+$',isa,re.M),case
assert 'SIM_EXIT=93' in (out/'negative.log').read_text()
dis=(out/'rv32uc-rvc.dis').read_text()
assert re.search(r'^\s*2ffe:\s+00158593\s+addi\s+a1,a1,1',dis,re.M)
print('PASS 48 archived raw binaries, SHA256 manifest and the actual hex consumed by the simulator')
print('PASS 39 UI + 8 UM + 1 UC; 15 unchanged stage-3.8 binaries; negative exit 93')
print('PASS rv32uc/rvc contains 32-bit ADDI at 0x2ffe crossing into 0x3000')
