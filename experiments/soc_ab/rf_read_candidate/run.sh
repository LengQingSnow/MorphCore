#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../.." && pwd)
up=${IBEX_WORK:-$HOME/projects/morphcore-ibex}/ibex
[[ $(git -C "$up" rev-parse HEAD) == a99f3d294090e3b975d66d7a1c4c0e9b13c754e8 ]]
tmp=${RF_AB_WORK:-$HOME/projects/morphcore-rf-read-compare}
mkdir -p "$tmp" "$here/results"
python3 -B "$here/prepare.py" "$up"
lib=/OpenROAD-flow-scripts/flow/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
mount=(--rm --pull=never --network none --cpus=1 --memory=1200m --user "$(id -u):$(id -g)" -v "$tmp:/work" -v "$here:/src:ro")
for v in baseline candidate; do
  if [[ $v == baseline ]]; then src="$up/rtl/ibex_register_file_ff.sv"; else src="$here/ibex_register_file_ff.sv"; fi
  docker run "${mount[@]}" -v "$up:/up:ro" -v "$src:/case.sv:ro" morphcore-ibex:3.8.1 sv2v --top=ibex_register_file_ff -DSYNTHESIS -I/up/vendor/lowrisc_ip/ip/prim/rtl \
    /up/rtl/ibex_cheriot_pkg.sv /up/rtl/ibex_pkg.sv /case.sv > "$tmp/$v.v"
  if [[ ${1:-run} == prep ]]; then continue; fi
  docker run "${mount[@]}" -e LIB="$lib" -e V="$v" --entrypoint bash morphcore-orfs-agent:local -c '
   cd /work; tool=/OpenROAD-flow-scripts/tools/install
   "$tool/yosys/bin/yosys" -Q -T -p "
     read_liberty -lib -ignore_miss_dir -ignore_miss_func $LIB
     read_verilog $V.v
     synth -flatten -top ibex_register_file_ff -noabc
     dfflibmap -liberty $LIB
     abc -liberty $LIB -D 10000
     delete t:\$scopeinfo
     clean
     check -assert
     stat -liberty $LIB
     write_verilog -noattr -noexpr -nohex -simple-lhs $V-mapped.v
   " > $V.log 2>&1 || { tail -20 $V.log; exit 1; }
   sed -E "s/^([[:space:]]*(wire|input|output) +)signed +/\\1/" $V-mapped.v > $V-sta.v
   "$tool/OpenROAD/bin/openroad" -no_init -exit /src/sta.tcl > $V-sta.log 2>&1 || { tail -20 $V-sta.log; exit 1; }
   '
  cp "$tmp/$v.log" "$tmp/$v-sta.log" "$here/results/"
done
