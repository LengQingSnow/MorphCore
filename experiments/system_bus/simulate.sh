#!/usr/bin/env bash
set -euo pipefail
export MAKEFLAGS=-j4
base=/work/system-bus-382
here=/project/experiments/system_bus
previous=/project/experiments/ibex_bringup
mkdir -p "$base/src"
cd "$base"
cp /project/rtl/soc/{morphcore_system_bus,morphcore_dma_bus_host}.sv \
   /project/experiments/sram22_array_int8/morphcore_dma.sv \
   "$here"/tb/{morphcore_bus_sim.sv,sim_main.cc} "$here/bus_sim.core" src/
fusesoc --cores-root=/work/ibex --cores-root="$base/src" run --target=sim --setup --build \
   morphcore:sim:system_bus >build.log 2>&1 || { tail -60 build.log; exit 1; }
sim="$base/build/morphcore_sim_system_bus_1.0/sim-verilator/Vmorphcore_bus_sim"
riscv64-unknown-elf-objcopy -O binary "$previous/results/hello.elf" hello.bin
riscv64-unknown-elf-gcc -march=rv32im_zicsr -mabi=ilp32 -nostdlib -nostartfiles -mno-relax \
  -Wl,--build-id=none -T "$previous/sw/link.ld" "$here/tb/faults.S" -o faults.elf
riscv64-unknown-elf-objcopy -O binary faults.elf faults.bin
for fw in hello faults; do python3 "$previous/tb/make_rom.py" "$fw.bin" "$fw.hex"; done
for scenario in hello-fast hello-slow faults-slow; do
  fw=${scenario%-*}
  speed=${scenario#*-}
  mkdir -p "$base/$scenario"
  cd "$base/$scenario"
  timeout 60s "$sim" +rom="$base/$fw.hex" "$fw" "$speed" >simulator.log
  python3 "$here/tb/check.py" "$fw" "$speed" "$base/$fw.hex" | tee checks.log
done
for scenario in hello-fast hello-slow faults-slow; do
  cd "$base/$scenario"
  mkdir -p "/results/$scenario"
  gzip -c bus.log > "/results/$scenario/bus.log.gz"
  cp checks.log console.log trace_core_00000000.log "/results/$scenario/"
  if [[ "$scenario" == hello-* ]]; then cp dma-ram.hex "/results/$scenario/"; fi
done
