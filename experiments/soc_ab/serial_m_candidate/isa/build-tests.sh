#!/usr/bin/env bash
set -euo pipefail
up=/cache/ibex/vendor/riscv-tests/isa
src=/project/experiments/ibex_bringup
old=/cache/morphcore-run/isa
mkdir -p /build/tests
cd /build/tests
# Some upstream tests deliberately align to or cross a 4 KiB code boundary.
sed 's/ROM (rx) : ORIGIN = 0, LENGTH = 4K/ROM (rx) : ORIGIN = 0, LENGTH = 64K/' "$src/sw/link.ld" > test-link.ld
printf 'case\tbinary_sha256\tbytes\tsource\n' > manifest.tsv
for s in "$up"/{rv32ui,rv32um,rv32uc}/*.S; do
  testid=${s#"$up"/}; testid=${testid%.S}
  dir=/build/tests/$testid; mkdir -p "$dir"
  if [[ -f "$old/$testid/test.bin" ]]; then
    cp "$old/$testid"/{test.bin,test.elf,test.hex} "$dir/"
    origin=stage3.8-cached
  else
    march=rv32im_zicsr_zifencei
    [[ "$testid" != rv32uc/* ]] || march=rv32imc_zicsr_zifencei
    riscv64-unknown-elf-gcc -march="$march" -mabi=ilp32 -mno-relax -nostdlib -nostartfiles -Wl,--build-id=none \
      -I"$src/tb" -I"$up/macros/scalar" -Dhello_main=isa_test_entry -Ttest-link.ld "$src/sw/start.S" "$s" -o "$dir/test.elf"
    riscv64-unknown-elf-objcopy -O binary "$dir/test.elf" "$dir/test.bin"
    python3 /suite/make-hex.py "$dir/test.bin" "$dir/test.hex"
    origin=pinned-upstream
  fi
  riscv64-unknown-elf-objdump -d -M no-aliases "$dir/test.elf" > "$dir/disassembly.txt"
  read -r hash _ < <(sha256sum "$dir/test.bin")
  printf '%s\t%s\t%s\t%s\n' "$testid" "$hash" "$(stat -c %s "$dir/test.bin")" "$origin" >> manifest.tsv
done
[[ $(wc -l <manifest.tsv) == 49 ]]
# Explicit failure is observed as a nonzero SIM_EXIT. Use the same proxy exit address as the suite.
printf '.section .vectors,"ax"\nj _start\n.section .start,"ax"\n.globl _start\n_start: li t0,0x20000004\nli t1,93\nsw t1,0(t0)\n1: j 1b\n' >negative.S
riscv64-unknown-elf-gcc -march=rv32i -mabi=ilp32 -nostdlib -nostartfiles -Wl,--build-id=none -T test-link.ld negative.S -o negative.elf
riscv64-unknown-elf-objcopy -O binary negative.elf negative.bin
python3 /suite/make-hex.py negative.bin negative.hex
