#!/usr/bin/env bash
set -euo pipefail
p=$(cd "$(dirname "$0")/.." && pwd -P)
out=${1:?specify a new working directory for the 32-bit ROM build}
mkdir -- "$out"
cd -- "$out"
riscv64-unknown-elf-gcc --version
riscv64-unknown-elf-objcopy --version
riscv64-unknown-elf-gcc -march=rv32imc_zicsr -mabi=ilp32 -Os -Wall -Werror -ffreestanding \
  -std=gnu11 -fno-strict-aliasing -fdata-sections -ffunction-sections -fno-builtin -nostdlib -nostartfiles -mno-relax -msmall-data-limit=0 \
  -I"$p"/firmware/include -I"$p"/firmware/drivers -I"$p"/firmware/apps -L"$p"/firmware/boot -T"$p"/firmware/boot/link.ld \
  -Wl,--gc-sections,--build-id=none,-Map=soc.map "$p"/firmware/boot/start.S "$p"/firmware/drivers/{peripherals,npu}.c \
  "$p"/firmware/apps/{main,inference}.c -lgcc -o soc.elf
riscv64-unknown-elf-objcopy -O binary soc.elf soc.bin
riscv64-unknown-elf-objdump -d soc.elf >soc.dis
riscv64-unknown-elf-size soc.elf
test "$(wc -c <soc.bin)" -eq 4288
echo '35ed2505a28c70f10bf8c8c295e1158d87a166d9b169083b4ee4cfdfb8949256  soc.bin' | sha256sum -c -
