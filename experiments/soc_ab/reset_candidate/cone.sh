#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../.." && pwd)
temp=$(mktemp -d)
trap 'rm -f "$temp"/{baseline,candidate}.json; rmdir "$temp"' EXIT
for v in baseline candidate; do
  docker run --rm --network none --pull=never --cpus=1 --memory=1200m --user "$(id -u):$(id -g)" -v "$temp:/tmp/cone" -v "$root:/project:ro" -e V="$v" --entrypoint bash morphcore-orfs-agent:local -c '
    base=/project/experiments/sram22_array_int8
    if [[ $V == candidate ]]; then sourcepath=/project/experiments/soc_ab/reset_candidate/src; else sourcepath=$base; fi
    p=/project/experiments/sram22_1k_finish
    /OpenROAD-flow-scripts/tools/install/yosys/bin/yosys -Q -T -p "
       read_verilog -lib $p/macro/sram22_256x32m4w8.v
       read_verilog -sv $p/sram22_probe.sv /project/experiments/rtl_agent/sky130_pe_finish_20261129_123031/rtl/eval6.sv /project/rtl/processing_element/morphcore_mac.sv /project/rtl/pe_array/morphcore_array.sv /project/rtl/pe_array/morphcore_array_4x4.sv $base/morphcore_sram_feeder.sv $sourcepath/morphcore_sram_int8_k2_direct.sv $sourcepath/morphcore_sram_mmio.sv
       chparam -set DOUBLE_BUFFER 1 -set SCRATCH_PORT 1 morphcore_sram_mmio
       hierarchy -check -top morphcore_sram_mmio
       proc; flatten; opt; memory_collect; opt; check -assert
       write_json /tmp/cone/$V.json
    "' > "$here/results/$v-cone-yosys.log" 2>&1
  python3 -B "$here/extract.py" "$temp/$v.json" "$v" | tee "$here/results/$v-cone.json"
done
