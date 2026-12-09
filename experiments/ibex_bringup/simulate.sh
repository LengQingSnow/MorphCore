#!/usr/bin/env bash
set -euo pipefail
stage=${1:-all}
case "$stage" in official|morphcore|all) ;; *) echo 'expected official, morphcore or all' >&2; exit 2;; esac
cd /work/ibex
export MAKEFLAGS=-j4
mkdir -p /project/results
if [[ "$stage" != morphcore ]]; then
  cfg=$(util/ibex_config.py small fusesoc_opts)
  VERILATOR='verilator -Wno-UNOPTFLAT' fusesoc --cores-root=. run --target=sim --setup --build lowrisc:ibex:ibex_simple_system $cfg >/work/official-build.log 2>&1 || { tail -60 /work/official-build.log; exit 1; }
  make -C examples/sw/simple_system/hello_test CC=riscv64-unknown-elf-gcc ARCH=rv32imc_zicsr hello_test.elf >/work/official-sw.log 2>&1 || { cat /work/official-sw.log; exit 1; }
  mkdir -p /work/official-run
  cd /work/official-run
  timeout 60s /work/ibex/build/lowrisc_ibex_ibex_simple_system_0/sim-verilator/Vibex_simple_system \
    --meminit=ram,/work/ibex/examples/sw/simple_system/hello_test/hello_test.elf > simulator.log
  python3 - <<'PY'
from pathlib import Path
lines = [line.strip().lower() for line in Path('ibex_simple_system.log').read_text().splitlines()]
assert lines[:3] == ['hello simple system', 'deadbeef', 'baadf00d'], lines
assert lines[3:] == ['tick!', 'tock!', 'tick!', 'tock!', 'tick!'], lines
print('PASS official Hello, both hex words and five timer interrupts')
PY
  cp ibex_simple_system.log /project/results/official-console.log
  cp simulator.log /project/results/official-sim.log
fi
if [[ "$stage" != official ]]; then
  bash /project/run-morphcore.sh
fi
