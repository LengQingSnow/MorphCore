#!/usr/bin/env bash
set -euo pipefail
work=/work/soc-final
p=/project
here=$p/experiments/soc_system
mkdir -p "$work"
cd "$work"
python3 "$here/gen_map.py" --check
riscv64-unknown-elf-gcc -march=rv32imc_zicsr -mabi=ilp32 -Os -Wall -Werror -ffreestanding \
  -std=gnu11 -fno-strict-aliasing -fdata-sections -ffunction-sections -fno-builtin -nostdlib -nostartfiles -mno-relax -msmall-data-limit=0 \
  -I$p/firmware/include -I$p/firmware/drivers -I$p/firmware/apps -L$p/firmware/boot -T$p/firmware/boot/link.ld \
  -Wl,--gc-sections,--build-id=none,-Map=soc.map $p/firmware/boot/start.S $p/firmware/drivers/{peripherals,npu}.c \
  $p/firmware/apps/{main,inference}.c -lgcc -o soc.elf
riscv64-unknown-elf-objcopy -O binary soc.elf soc.bin
riscv64-unknown-elf-objdump -d soc.elf >soc.dis
riscv64-unknown-elf-size soc.elf
python3 - <<'PY'
from pathlib import Path
import struct
raw=Path('soc.bin').read_bytes()
assert 128<len(raw)<=16384, len(raw)
with open('morphcore_boot_rom.sv','w') as f:
    print('module morphcore_boot_rom(input logic clk_i,en_i,input logic [11:0] word_i,output logic [31:0] data_o);',file=f)
    print('always_ff @(posedge clk_i) if(en_i) case(word_i)',file=f)
    for i,(w,) in enumerate(struct.iter_unpack('<I',raw+b'\0'*(-len(raw)%4))):
        if w: print(f"12'd{i}: data_o<=32'h{w:08x};",file=f)
    print('default: data_o<=0; endcase\nendmodule',file=f)
PY
up=/work/morphcore-run/build/morphcore_sim_ibex_bringup_1.0/sim-verilator/morphcore_sim_ibex_bringup_1.0.vc
if [[ ! -f "$up" ]]; then
  fusesoc --cores-root=/work/ibex --cores-root=/project/experiments/ibex_bringup run --target=sim --setup morphcore:sim:ibex_bringup
  up="$PWD/build/morphcore_sim_ibex_bringup_1.0/sim-verilator/morphcore_sim_ibex_bringup_1.0.vc"
fi
python3 "$here/collect_sources.py" "$1" "$up" "$work" > "build-$1.log" 2>&1 || { tail -35 "build-$1.log"; exit 1; }
