#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../.." && pwd)
cache=${IBEX_WORK:-$HOME/projects/morphcore-ibex}
base="$root/experiments/soc_timing/variants/prefetch"
mkdir -p "$here/generated" "$here/rtl" "$cache/soc-timing/serial_m"
python3 - "$base" "$here" <<'PY'
from pathlib import Path
import sys
base,work=map(Path,sys.argv[1:])
top=(base/'rtl/morphcore_soc.sv').read_text()
key="    .WritebackStage(1'b1), .BranchTargetALU(1'b1),"
assert top.count(key)==1
(work/'rtl/morphcore_soc.sv').write_text(top.replace(key,key+'\n    .RV32M(ibex_pkg::RV32MSlow),'))
PY
args=(docker run --rm --network none --cpus=2 --user "$(id -u):$(id -g)" -e HOME=/work/user-home -v "$cache:/work:ro"
 -v "$cache/soc-timing/serial_m:/work/soc-final" -v "$root:/project:ro"
 -v "$here/generated:/project/experiments/soc_system/generated")
(cd "$base" && sha256sum -c overrides.sha256)
for file in "$base"/rtl/*.sv; do
 name=$(basename "$file")
 if [[ "$name" == morphcore_soc.sv ]]; then file="$here/rtl/$name"; fi
 if [[ -f "$root/experiments/sram22_array_int8/$name" ]]; then target="/project/experiments/sram22_array_int8/$name"
 elif [[ -f "$root/rtl/soc/$name" ]]; then target="/project/rtl/soc/$name"
 elif [[ -f "$root/experiments/sram22_1k_finish/$name" ]]; then target="/project/experiments/sram22_1k_finish/$name"
 elif [[ "$name" == ibex_prefetch_buffer.sv ]]; then target="/work/morphcore-run/build/morphcore_sim_ibex_bringup_1.0/sim-verilator/src/lowrisc_ibex_ibex_core_0.1/rtl/$name"
 else echo "Unknown override: $name" >&2; exit 2; fi
 args+=(-v "$file:$target:ro")
done
"${args[@]}" morphcore-ibex:3.8.1 bash /project/experiments/soc_system/compile.sh rtl
python3 - "$base/generated" "$here/generated" <<'PY'
from pathlib import Path
from difflib import unified_diff
import json, sys
base,work=map(Path,sys.argv[1:])
diff=list(unified_diff((base/'morphcore_soc.v').read_text().splitlines(True),(work/'morphcore_soc.v').read_text().splitlines(True),fromfile='prefetch/morphcore_soc.v',tofile='serial_m/morphcore_soc.v'))
(work/'candidate.diff').write_text(''.join(diff))
changes=[x for x in diff if x.startswith(('+','-')) and not x.startswith(('+++','---'))]
assert len(changes)==1 and '.RV32M(' in changes[0], changes[:10]
a,b=(json.loads((d/'sha256.json').read_text()) for d in [base,work])

for k in a:
    if k not in ['rtl/soc/morphcore_soc.sv','generated/morphcore_soc.v','firmware ELF']:
        assert a[k]==b[k],k
PY
cmp "$cache/soc-timing/prefetch/soc.bin" "$cache/soc-timing/serial_m/soc.bin"
(cd "$cache/soc-timing" && sha256sum {prefetch,serial_m}/soc.{elf,bin}) > "$here/generated/firmware.sha256"
(cd "$here/generated" && sha256sum morphcore_soc.v >source.sha256)
cat "$here/generated/candidate.diff"
