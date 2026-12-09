#!/usr/bin/env bash
# Selected unmodified upstream programs use the same CPU, memories and MMIO exit as hello.
set -euo pipefail
base=/work/morphcore-run
up=/work/ibex/vendor/riscv-tests/isa
sim="$base/build/morphcore_sim_ibex_bringup_1.0/sim-verilator/Vmorphcore_ibex_minimal"
mkdir -p "$base/isa"
summary="$base/isa/summary.log"
: > "$summary"
for test in rv32ui/{add,sub,beq,bne,jal,jalr,lb,lbu,lh,lw,sb,sh,sw} rv32um/{mul,div}; do
  mkdir -p "$base/isa/$test"
  cd "$base/isa/$test"
  riscv64-unknown-elf-gcc -march=rv32im_zicsr -mabi=ilp32 -nostdlib -nostartfiles -mno-relax \
    -Wl,--build-id=none -I/project/tb -I"$up/macros/scalar" -Dhello_main=isa_test_entry \
    -T /project/sw/link.ld /project/sw/start.S "$up/$test.S" -o test.elf
  riscv64-unknown-elf-objcopy -O binary test.elf test.bin
  python3 /project/tb/make_rom.py test.bin test.hex
  timeout 60s "$sim" +rom="$PWD/test.hex" >simulator.log
  grep -q '^SIM_EXIT=0 ' simulator.log
  printf 'PASS %-15s %s\n' "$test" "$(grep '^SIM_EXIT=' simulator.log)" >> "$summary"
done
cp "$summary" /project/results/isa-tests.log
cat "$summary"
