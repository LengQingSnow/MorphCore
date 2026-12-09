#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../../.." && pwd)
cache=${IBEX_WORK:-$HOME/projects/morphcore-ibex}
scratch="$cache/soc-timing/serial_m/isa"
mkdir -p "$scratch" "$here/results"
[[ $(git -C "$cache/ibex" rev-parse HEAD) == a99f3d294090e3b975d66d7a1c4c0e9b13c754e8 ]]
grep -q f163ddfc9b0bf78fb8180012ffcfc93427f780f0 "$cache/ibex/vendor/riscv_tests.lock.hjson"
python3 -B "$here/prepare.py" "$scratch" | tee "$here/results/source.log"
args=(docker run --rm --pull=never --network none --cpus=1 --memory=600m --memory-swap=600m --user "$(id -u):$(id -g)" -v "$root:/project:ro" -v "$here:/suite:ro" -v "$cache:/cache:ro" -v "$scratch:/build" -w /build morphcore-ibex:3.8.1)
"${args[@]}" bash /suite/build-tests.sh > "$here/results/build-tests.log" 2>&1 || { tail -35 "$here/results/build-tests.log"; exit 1; }
"${args[@]}" bash -ec '
 verilator --cc --exe --build -j 1 -Wno-fatal --top-module isa_soc --Mdir obj_dir \
  /build/isa_soc.sv /project/experiments/soc_ab/serial_m_candidate/generated/morphcore_soc.v /suite/isa_main.cc >/build/build-model.log 2>&1 || { tail -35 /build/build-model.log; exit 1; }
 cd /build/tests
 c=0
 while read -r id hash bytes origin; do
   [[ $id != case ]] || continue
   /build/obj_dir/Visa_soc +rom="$PWD/$id/test.hex" > "$id/sim.log" || { echo "FAIL $id"; cat "$id/sim.log"; exit 1; }
   grep -q "^SIM_EXIT=0 " "$id/sim.log" || exit 1
   printf "%-17s %s\n" "$id" "$(grep ^SIM_EXIT "$id/sim.log")"
   c=$((c+1))
 done <manifest.tsv
 [[ $c == 48 ]]
 set +e
 /build/obj_dir/Visa_soc +rom="$PWD/negative.hex" > negative.log
 rc=$?; set -e
 [[ $rc == 1 ]] && grep -q "^SIM_EXIT=93 " negative.log || exit 1
 printf "PASS %d official test programs; negative control %s\n" "$c" "$(cat negative.log)"
 ' | tee "$here/results/isa.log"
cp "$scratch/tests/manifest.tsv" "$here/results/"
# Preserve 48 actual binaries with their hashes and the UC disassembly on the project drive.
(cd "$scratch/tests" && tar czf "$here/results/test-binaries.tgz" -- */*/test.bin)
cp "$scratch/tests/rv32uc/rvc/disassembly.txt" "$here/results/rv32uc-rvc.dis"
cp "$scratch/tests/negative.log" "$here/results/"
python3 -B "$here/verify.py" "$scratch/tests" | tee "$here/results/verify.log"
