#!/usr/bin/env bash
# Synthesize an identical MMIO wrapper and bind either PE implementation.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
out="$here/results"
mkdir -p "$out"
work=$(mktemp -d)
trap '/bin/rm -f "$work"/{libfunc.v,tb.sv,original/{mapped.v,sta_mapped.v,sim,workload.vcd},eval6/{mapped.v,sta_mapped.v,sim,workload.vcd}}; rmdir "$work"/{original,eval6} "$work" 2>/dev/null || true' EXIT
python3 "$here/verify.py" emit "$work/tb.sv"
docker run --rm --network none --user "$(id -u):$(id -g)" --cpus=2 --memory=2g \
  -v "$work:/work" -v "$root:/src:ro" -v "$out:/out" --entrypoint bash openroad/orfs:latest \
  -c 'set -eu
  export PLATFORM=/OpenROAD-flow-scripts/flow/platforms/sky130hd
  export LIB="$PLATFORM/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"
  bin=/OpenROAD-flow-scripts/tools/install
  cd /work
  "$bin/yosys/bin/yosys" -V > /out/tools.txt
  "$bin/OpenROAD/bin/openroad" -version >> /out/tools.txt
  sha256sum "$LIB" >> /out/tools.txt
  "$bin/yosys/bin/yosys" -Q -T -p "read_liberty -ignore_miss_dir -ignore_miss_func -ignore_miss_data_latch $LIB; write_verilog -noattr libfunc.v" > /out/libmodel.log 2>&1
  for variant in original eval6; do
    mkdir "$variant"
    cd "$variant"
    pe=/src/experiments/rtl_agent/sky130_pe_finish_20261129_123031/rtl/$variant.sv
    wrapper=/src/rtl/npu/precision_dot_mmio.sv
    "$bin/yosys/bin/yosys" -Q -T -p "
      read_liberty -lib -ignore_miss_dir -ignore_miss_func $LIB
      read_verilog -sv $pe $wrapper
      synth -top precision_dot_mmio -flatten -noabc
      dfflibmap -liberty $LIB
      abc -D 10000 -liberty $LIB
      delete t:\$scopeinfo
      clean
      check -assert
      stat -liberty $LIB
      write_verilog -noattr -noexpr -nohex -simple-lhs mapped.v
    " > /out/$variant-synth.log 2>&1
    cd ..
  done'
for variant in original eval6; do
  cd "$work/$variant"
  iverilog -g2012 -s tb_precision -o sim ../libfunc.v mapped.v ../tb.sv
  vvp ./sim +dump > "$out/$variant-gate.log"
  grep -q '^PRECISION_TB_PASS' "$out/$variant-gate.log"
  docker run --rm --network none --user "$(id -u):$(id -g)" --cpus=2 --memory=2g \
    -v "$work/$variant:/work" -v "$root:/src:ro" -w /work \
    -e PLATFORM=/OpenROAD-flow-scripts/flow/platforms/sky130hd \
    -e LIB=/OpenROAD-flow-scripts/flow/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib \
    --entrypoint /OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad openroad/orfs:latest \
    -no_init -exit /src/experiments/soc_precision/sta.tcl > "$out/$variant-sta.log" 2>&1
done
docker image inspect --format '{{.Id}}' openroad/orfs:latest >> "$out/tools.txt"
grep -h 'Chip area for module' "$out"/{original,eval6}-synth.log
grep -h -E 'worst slack|max delay|^Total' "$out"/{original,eval6}-sta.log
