"""Reuse FuseSoC's resolved upstream Ibex primitives; append only integrated MorphCore RTL."""
from pathlib import Path
import argparse, subprocess, hashlib, json

p=argparse.ArgumentParser()
p.add_argument('mode',choices=['sim','rtl'])
p.add_argument('vc',type=Path)
p.add_argument('work',type=Path)
args=p.parse_args()
root=Path('/project')
here=root/'experiments/soc_system'
work=args.work
lines=args.vc.read_text().splitlines()
upstream=[]
inc=[]
waivers=[]
for line in lines:
    if line.startswith('+incdir+'):
        inc.append(str(args.vc.parent/line.removeprefix('+incdir+')))
    elif line.startswith('src/') and not ('morphcore_sim_' in line or 'ibex_tracer' in line or 'ibex_top_tracing' in line):
        if line.endswith(('.sv','.v')): upstream.append(args.vc.parent/line)
        elif line.endswith('.vlt'): waivers.append(args.vc.parent/line)
probe=root/'experiments/sram22_1k_finish'
npu=root/'experiments/sram22_array_int8'
npu_order='morphcore_sram_feeder morphcore_sram_int8_k2_direct morphcore_sram_mmio morphcore_dma morphcore_gemm_scheduler morphcore_npu_gemm morphcore_argmax morphcore_requant morphcore_npu_post morphcore_conv_fetch morphcore_pool2d morphcore_npu_conv morphcore_npu_command'.split()
local=[root/'rtl/soc/morphcore_map_pkg.sv',probe/'sram22_probe.sv',root/'experiments/rtl_agent/sky130_pe_finish_20261129_123031/rtl/eval6.sv',
       root/'rtl/processing_element/morphcore_mac.sv',root/'rtl/pe_array/morphcore_array.sv',root/'rtl/pe_array/morphcore_array_4x4.sv',
       *(npu/(n+'.sv') for n in npu_order),root/'rtl/npu/precision_dot_mmio.sv',root/'rtl/peripherals/morphcore_peripherals.sv',
       *(root/'rtl/soc'/(n+'.sv') for n in ['morphcore_system_bus','morphcore_dma_bus_host','morphcore_npu_device','morphcore_soc_memory']),
       work/'morphcore_boot_rom.sv',root/'rtl/soc/morphcore_soc.sv']
if args.mode=='sim':
    cmd=['verilator','--cc','--exe','--build','-j','3','--Mdir',str(work/'obj_dir'),'--top-module','morphcore_soc',
         '--unroll-count','72','-Wno-UNOPTFLAT','-Wno-fatal','-DDISABLE_PRIM_CDC_RAND_DELAY',
         *['-I'+d for d in inc],*waivers,*upstream,probe/'macro/sram22_256x32m4w8.v',*local,here/'tb/serial_main.cc']
    subprocess.run(cmd,check=True)
else:
    output=here/'generated'; output.mkdir(exist_ok=True)
    # The SRAM remains an external hard macro. The behavioral SRAM model belongs only to RTL simulation.
    cmd=['sv2v','--top=morphcore_soc','-DSYNTHESIS','-DDISABLE_PRIM_CDC_RAND_DELAY',
         *['-I'+d for d in inc],*upstream,*local]
    with (work/'full.tmp.v').open('w') as f: subprocess.run(cmd,stdout=f,check=True)
    from shutil import copyfile
    copyfile(work/'full.tmp.v',output/'morphcore_soc.v')
    hashes={str(f.relative_to(root)):hashlib.sha256(f.read_bytes()).hexdigest() for f in local if f.is_relative_to(root)}
    hashes['firmware ELF']=hashlib.sha256((work/'soc.elf').read_bytes()).hexdigest()
    hashes['generated/morphcore_soc.v']=hashlib.sha256((output/'morphcore_soc.v').read_bytes()).hexdigest()
    (output/'sha256.json').write_text(json.dumps(hashes,indent=2)+'\n')
