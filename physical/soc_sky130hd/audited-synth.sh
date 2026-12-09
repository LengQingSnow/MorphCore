#!/usr/bin/env bash
# Preserve the RTL-derived generic logic and the mapped logic in the same register namespace.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
variant=${1:?physical variant}
rtl=$(realpath -e "${2:?its exact RTL}")
[[ "$variant" =~ ^[a-zA-Z0-9_]+$ && "$rtl" == "$root/"* ]]
rel=${rtl#"$root/"}
flow="$HOME/.local/share/morphcore/orfs_flow/flow"
target="$here/artifacts/results/sky130hd/morphcore_soc/$variant"
test -s "$target/1_synth.v"
out="$here/evidence/$variant/synthesis-audit-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$out"
sha256sum "$rtl" "$target/1_synth.v" "$flow/scripts/synth.tcl" "$here/config.mk" "$flow/platforms/sky130hd/work_around_yosys/formal_pdk.v" > "$out/inputs.sha256"
python3 - "$flow/scripts/synth.tcl" "$out/synth.tcl" <<'PY'
from pathlib import Path
import sys
text=Path(sys.argv[1]).read_text()
needle='puts "abc '
assert text.count(needle)==1
text=text.replace(needle, 'design -push-copy\nwrite_verilog -noattr -norename /audit/reference.v\ndesign -pop\n'+needle)
text+='\nwrite_verilog -noattr -norename /audit/mapped.v\n'
Path(sys.argv[2]).write_text(text)
PY
python3 - "$flow/scripts/synth_preamble.tcl" "$out/synth_preamble.tcl" <<'PY'
from pathlib import Path
import sys
p=Path(sys.argv[1])
s=p.read_text()
line='  synth -top $::env(DESIGN_NAME) -run fine: {*}$synth_args'
assert s.count(line)==1
s=s.replace(line, """  synth -top $::env(DESIGN_NAME) -run fine:check -noabc {*}$synth_args
  set audit_old_dir [pwd]
  cd /audit
  abc -nocleanup -showtmp
  foreach filename [glob -nocomplain /audit/tmp/yosys-abc-*/stdcells.genlib] {
    file copy -force $filename /audit/generic.genlib
  }
  cd $audit_old_dir
  opt -fast
  synth -top $::env(DESIGN_NAME) -run check: {*}$synth_args""")
Path(sys.argv[2]).write_text(s)
PY
mkdir -p "$out/tmp"
name="morphcore-synthesis-audit-$(date +%s)"
docker run -d --name "$name" --network none --cpus=2 --memory=1000m --memory-swap=1200m \
  -v "$flow:/orfs-flow/flow:ro" -v "$out/synth.tcl:/orfs-flow/flow/scripts/synth.tcl:ro" \
  -v "$out/synth_preamble.tcl:/orfs-flow/flow/scripts/synth_preamble.tcl:ro" \
  -v "$root:/morphcore:ro" -v "$out:/audit" -e TMPDIR=/audit/tmp \
  -v "$target:/physical:ro" -e RTL_REL="$rel" -e VARIANT="$variant" -w /orfs-flow/flow --entrypoint bash morphcore-orfs-agent:local -ec '
    set -o pipefail
    tools=/OpenROAD-flow-scripts/tools/install
    abc="$tools/yosys/bin/yosys-abc"
    make FLOW_HOME=/orfs-flow/flow WORK_HOME=/work DESIGN_CONFIG=/morphcore/physical/soc_sky130hd/config.mk \
      "VERILOG_FILES=/morphcore/$RTL_REL" FLOW_VARIANT="$VARIANT" NUM_CORES=3 \
      "OPENROAD_EXE=$tools/OpenROAD/bin/openroad" "YOSYS_EXE=$tools/yosys/bin/yosys" KLAYOUT_CMD=/usr/bin/klayout synth > /audit/synthesis.log 2>&1
    result="/work/results/sky130hd/morphcore_soc/$VARIANT"
    for file in 1_synth.rtlil 1_synth.v; do
        sha256sum "$result/$file" "/physical/$file" >> /audit/replay.sha256
        cmp "$result/$file" "/physical/$file"
    done
    echo PHYSICAL_REPLAY_BYTE_IDENTICAL > /audit/replay.status
    cd /audit
    d=$(echo _tmp_yosys-abc-*)
    test -s "$d/output.blif"; test -s generic.genlib
    "$abc" -c "read_library generic.genlib; cec -T 750 $d/input.blif $d/output.blif" > /audit/generic-abc-cec.log
    grep -q "Networks are equivalent" /audit/generic-abc-cec.log
    echo GENERIC_ABC_PROVEN >> /audit/replay.status
  '
echo "$name"
