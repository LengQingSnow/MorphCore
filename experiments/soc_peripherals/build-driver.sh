#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
mkdir -p "$here/results"
docker run --rm --user "$(id -u):$(id -g)" -v "$root:/project:ro" -v "$here/results:/out" \
    morphcore-ibex:3.8.1 bash -c '
      set -eu
      cd /project/firmware/drivers
      for unit in peripherals npu; do
        riscv64-unknown-elf-gcc -march=rv32imc_zicsr -mabi=ilp32 -ffreestanding -Os \
          -Wall -Wextra -Werror -c "$unit.c" -o "/out/$unit.o"
      done
      riscv64-unknown-elf-gcc --version | head -1
      riscv64-unknown-elf-size /out/peripherals.o /out/npu.o
      riscv64-unknown-elf-readelf -h /out/peripherals.o /out/npu.o | grep -E "Class:|Machine:|Flags:"
      riscv64-unknown-elf-nm -g /out/peripherals.o /out/npu.o
    ' | tee "$here/results/driver-build.log"
