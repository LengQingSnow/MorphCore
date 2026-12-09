#!/usr/bin/env bash
set -euo pipefail
dir=/work/morphcore-run
mkdir -p "$dir"
cd "$dir"
gcc=riscv64-unknown-elf-gcc
"$gcc" -march=rv32im_zicsr -mabi=ilp32 -Os -ffreestanding -nostdlib -nostartfiles \
  -mno-relax -msmall-data-limit=0 -Wl,--build-id=none -T /project/sw/link.ld \
  /project/sw/start.S /project/sw/hello.c -o hello.elf
riscv64-unknown-elf-objcopy -O binary hello.elf hello.bin
riscv64-unknown-elf-objdump -d hello.elf > hello.dis
riscv64-unknown-elf-nm -n hello.elf > hello.sym
python3 /project/tb/make_rom.py hello.bin hello.hex
fusesoc --cores-root=/work/ibex --cores-root=/project run --target=sim --setup --build \
  morphcore:sim:ibex_bringup >/work/morphcore-build.log 2>&1 || { tail -60 /work/morphcore-build.log; exit 1; }
timeout 60s ./build/morphcore_sim_ibex_bringup_1.0/sim-verilator/Vmorphcore_ibex_minimal +rom="$dir/hello.hex" > simulator.log
python3 /project/tb/check.py | tee checks.log
cp console.log simulator.log bus.log checks.log hello.elf hello.dis hello.sym trace_core_00000000.log /project/results/

bash /project/tb/run-isa.sh
