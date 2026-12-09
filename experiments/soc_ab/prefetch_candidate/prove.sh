#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../.." && pwd)
up=${IBEX_WORK:-$HOME/projects/morphcore-ibex}/ibex
[[ $(git -C "$up" rev-parse HEAD) == a99f3d294090e3b975d66d7a1c4c0e9b13c754e8 ]]
mkdir -p "$here/results"
python3 -B "$here/prepare.py" "$up" >"$here/results/source-hashes.txt"
# Snapshot the exact upstream control block and independently converted FIFO for both sides.
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
for variant in base candidate negative; do
  for ra in 0 1; do
    if [[ $variant == base ]]; then source="$up/rtl/ibex_prefetch_buffer.sv"; else source="$here/ibex_prefetch_buffer.sv"; fi
    if [[ $variant == negative ]]; then
      sed 's/assign fetch_inc_d = valid_new_req \& ~valid_req_q;/assign fetch_inc_d = valid_new_req \& ~valid_req_q \& ~branch_i;/' "$source" > "$work/mutated.sv"
      source="$work/mutated.sv"
    fi
    cat > "$work/wrapper.sv" <<EOF
module test_prefetch(
  input clk_i,rst_ni,req_i,branch_i,input [31:0] addr_i,input ready_i,
  output valid_o,output [31:0] rdata_o,addr_o,output err_o,err_plus2_o,
  input cheriot_force_uc_i,output instr_req_o,input instr_gnt_i,
  output [31:0] instr_addr_o,input [31:0] instr_rdata_i,input instr_err_i,instr_rvalid_i,output busy_o
);
  ibex_prefetch_buffer #(.ResetAll(1'b$ra)) dut(.*);
endmodule
EOF
    docker run --rm --network none --user "$(id -u):$(id -g)" --cpus=1 --memory=600m -v "$up:/up:ro" -v "$work:/work" -v "$source:/case.sv:ro" \
      morphcore-ibex:3.8.1 sv2v --top=test_prefetch -DSYNTHESIS -I/up/vendor/lowrisc_ip/ip/prim/rtl \
      /up/rtl/ibex_fetch_fifo.sv /case.sv /work/wrapper.sv > "$work/$variant-$ra.v"
  done
done
for ra in ${1:-0 1}; do
  [[ "$ra" == 0 || "$ra" == 1 ]] || exit 2
  for side in candidate negative; do
    ident=$side-$ra
    cat > "$work/$ident.eqy" <<EOF
[gold]
read_verilog /work/base-$ra.v
[gate]
read_verilog /work/$side-$ra.v
[script]
prep -flatten -top test_prefetch
memory_map
opt -full
check -assert
[strategy sat]
use sat
depth 12
EOF
    set +e
    docker run --rm --pull=never --network none --cpus=1 --memory=1200m \
      -v "$work:/work" -v "$root/physical/soc_sky130hd/tools:/stage:ro" \
      -v /usr/lib/python3/dist-packages/click:/runtime/click:ro -e PYTHONPATH=/runtime \
      -e PATH=/stage/eqy/bin:/OpenROAD-flow-scripts/tools/install/yosys/bin:/usr/local/bin:/usr/bin:/bin \
      --user "$(id -u):$(id -g)" --entrypoint /stage/eqy/bin/eqy morphcore-orfs-agent:local \
      -j 1 -d "/work/$ident" "/work/$ident.eqy" > "$here/results/$ident.log" 2>&1
    status=$?
    set -e
    if [[ $side == candidate ]]; then
      [[ $status == 0 ]] && grep -q 'DONE (PASS' "$here/results/$ident.log" || { tail -22 "$here/results/$ident.log"; exit 1; }
    else
      [[ $status != 0 ]] && grep -q 'Failed to prove equivalence of partition test_prefetch.dut.fetch_addr_q' "$here/results/$ident.log" || { tail -22 "$here/results/$ident.log"; exit 1; }
    fi
    tail -2 "$here/results/$ident.log"
  done
done
