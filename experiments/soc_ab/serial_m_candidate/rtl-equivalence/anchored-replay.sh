#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../../.." && pwd); p="$root/physical/soc_sky130hd"
variant=serial_m_rim_north_10ns
orig="$p/evidence/$variant/synthesis-audit-20261203-014342"
flow="$HOME/.local/share/morphcore/orfs_flow/flow"
work=${MORPH_LEC_WORK:-$HOME/projects/morphcore-ibex/soc-timing/serial_m/front-proof}/exact
mkdir -p "$work/tmp" "$here/results"
python3 - "$orig" "$work" <<'PY'
from pathlib import Path
import sys
orig,work=map(Path,sys.argv[1:])
s=(orig/'synth_preamble.tcl').read_text()
needle='-run :fine {*}$synth_args'
assert s.count(needle)==1
s=s.replace(needle, '-run :fine -encfile /audit/recoding.txt {*}$synth_args')
(work/'pre.tcl').write_text(s)
s=(orig/'synth.tcl').read_text()
needle='# Technology mapping of latches'
assert s.count(needle)==1
s=s.replace(needle, 'design -push-copy\nwrite_rtlil /audit/before-dff.il\ndesign -pop\n'+needle)
(work/'synth.tcl').write_text(s)
PY
docker run --rm --ulimit core=0 --pull=never --network none --cpus=1 --memory=900m --memory-swap=900m --user "$(id -u):$(id -g)" \
 -v "$flow:/orfs-flow/flow:ro" -v "$work/synth.tcl:/orfs-flow/flow/scripts/synth.tcl:ro" \
 -v "$work/pre.tcl:/orfs-flow/flow/scripts/synth_preamble.tcl:ro" -v "$work:/audit" -v "$root:/morphcore:ro" -e TMPDIR=/audit/tmp \
 -v "$work:/work" -e VARIANT="$variant" -w /orfs-flow/flow --entrypoint bash morphcore-orfs-agent:local -ec '
 tools=/OpenROAD-flow-scripts/tools/install
 make FLOW_HOME=/orfs-flow/flow WORK_HOME=/work DESIGN_CONFIG=/morphcore/physical/soc_sky130hd/config.mk \
  VERILOG_FILES=/morphcore/experiments/soc_ab/serial_m_candidate/generated/morphcore_soc.v FLOW_VARIANT="$VARIANT" NUM_CORES=3 \
  OPENROAD_EXE="$tools/OpenROAD/bin/openroad" YOSYS_EXE="$tools/yosys/bin/yosys" KLAYOUT_CMD=/usr/bin/klayout synth >/audit/replay.log 2>&1 || { tail -25 /audit/replay.log; exit 1; }'
python3 - "$orig" "$work" <<'PY' | tee "$here/results/exact-anchor.log"
from hashlib import sha256
from pathlib import Path
import sys
o,w=map(Path,sys.argv[1:])
for rel in ('_tmp*/input.blif','_tmp*/output.blif','reference.v','mapped.v'):
    a=next(o.glob(rel)); b=next(w.glob(rel))
    ab,bb=a.read_bytes(),b.read_bytes()
    if rel.endswith('/output.blif'):
        # ABC writes its wall clock into the first comment; compare the whole netlist beneath it.
        for raw in (ab,bb): assert raw.startswith(b'# Benchmark "netlist" written by ABC on ')
        ab=ab.split(b'\n',1)[1]; bb=bb.split(b'\n',1)[1]
    x=sha256(ab).hexdigest(); y=sha256(bb).hexdigest()
    print(rel,x,y,'IDENTICAL' if x==y else 'DIFFERENT',flush=True)
    assert x==y
PY
cp "$work/recoding.txt" "$here/results/recoding.txt"
python3 "$here/check-frontend.py" "$root" "$work" | tee "$here/results/frontend-identity.log"
