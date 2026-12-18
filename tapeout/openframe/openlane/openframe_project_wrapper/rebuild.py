#!/usr/bin/env python3
"""Rebuild only the OpenFrame user wrapper, using the packaged, routed MorphCore."""
import argparse,hashlib,os,shutil,subprocess,sys
from pathlib import Path
R=Path(__file__).resolve().parent
P=R.parents[1]
IMAGE='sha256:0a65aa84a070345024809f883ecf48279af750346f3984307c40b5300c619d90'
RECIPE='elaborate.ys check_gl.ys route.py hd_blackbox.v stream.py normalize_sram.py verify_gds.py audit.py extract.tcl build.sh antenna_projection.py antenna_projection.tcl antenna_joint.py antenna_joint.tcl'.split()
def sha(f):
 h=hashlib.sha256()
 with f.open('rb') as src:
  for b in iter(lambda:src.read(1048576),b''):h.update(b)
 return h.hexdigest()
def configured_inputs(deck):
 cf='/t/handoff_20261215/verification/'
 ref='/t/upstream/openframe_user_project/'
 m={'/core/6_final.gds':P/'support/physical_core/morphcore_soc.gds',
    '/core/6_final.def':P/'def/morphcore_soc.def',
    cf+'runtime/site/cf_precheck/drc_scripts/sky130A_mr.drc':Path(deck).resolve(strict=True),
    cf+'golden/gds/openframe_project_wrapper_empty.gds':P/'support/openframe/openframe_project_wrapper_empty.gds',
    cf+'golden/def/openframe_project_wrapper.def':P/'support/openframe/openframe_golden.def',
    '/t/integration/pin-map.csv':P/'verilog/dv/pin-map.csv',
    '/t/handoff_20261215/dv/project_files/verilog/rtl/openframe_project_wrapper.v':P/'verilog/rtl/openframe_project_wrapper.v',
    ref+'ip/CF_gpio_config/rtl/CF_gpio_config.v':P/'ip/CF_gpio_config/rtl/CF_gpio_config.v',
    ref+'openlane/openframe_project_wrapper/fixed_dont_change/openframe_project_wrapper.def':R/'fixed_dont_change/openframe_project_wrapper.def'}
 for f in ('macro.cfg','morphcore_soc.blackbox.v','morphcore_soc.lef'):
  m['/t/integration/'+f]=R/'inputs'/f
 for n in ('vccd1_connection','vssd1_connection'):
  for suffix,dest in [('gds','support/bridges'),('lef','lef'),('v','verilog/gl')]:
   src='verilog/gl' if suffix=='v' else suffix
   m[ref+src+'/'+n+'.'+suffix]=P/dest/(n+'.'+suffix)
 return m
def verify_inputs(mapping,index):
 found=set()
 for row in index.read_text(encoding='utf8').splitlines():
  sig,name=row.split(None,1)
  if name in found or name not in mapping or sha(mapping[name])!=sig:
   raise ValueError('Assembly input differs from archived build '+name)
  found.add(name)
 if len(found)!=11:raise ValueError('Incomplete assembly evidence')
 for target,item in mapping.items():
  if not item.is_file() or item.is_symlink() or not target.startswith(('/t/','/core/')):
   raise ValueError('Invalid mount '+target)
 return len(found)
def check_dir(p):
 path=p.resolve()
 if path==P or P in path.parents or path.exists():
  raise ValueError('Use a new, independent work directory outside this release.')
 return path
def mask_dates_bytes(b):
 # Ignore *only* the 12 signed 16-bit creation and modification fields on BGNLIB and BGNSTR.
 x=bytearray(b)
 pos=0
 while pos<len(x):
  n=int.from_bytes(x[pos:pos+2],'big')
  if n<4 or n%2 or pos+n>len(x):raise ValueError('Invalid GDS record length')
  if x[pos+2] in (1,5):
   if n!=28 or x[pos+3]!=2:raise ValueError('Invalid GDS timestamp record')
   x[pos+4:pos+n]=bytes(24)
  pos+=n
 return x
def fingerprint(p):
 return hashlib.sha256(mask_dates_bytes(p.read_bytes())).hexdigest()
def mount(p,target,ro=True):
 if ',' in str(p):raise ValueError('Choose paths without commas.')
 return ['--mount',f'type=bind,source={p},target={target}'+(',readonly' if ro else '')]
def main():
 parser=argparse.ArgumentParser(description=__doc__)
 parser.add_argument('--deck',type=Path,required=True,help='sky130A_mr.drc from cf-precheck 1.4.0')
 parser.add_argument('--out',type=Path,help='new external directory, omit for input validation only')
 args=parser.parse_args()
 subprocess.run([sys.executable,'-B',str(P/'verify_release.py')],cwd=P,check=True)
 inputs=configured_inputs(args.deck)
 n=verify_inputs(inputs,P/'reports/integration/inputs.sha256')
 print(n,'hashed assembly inputs checked, including the external rule deck.',flush=True)
 if args.out is None:return
 dest=check_dir(args.out)
 dest.mkdir()
 for f in RECIPE:shutil.copyfile(R/'recipe'/f,dest/f)
 cmd=['docker','run','--rm','--pull=never','--network=none','--read-only','--cpus=1','--memory=1400m','--memory-swap=1400m','--tmpfs','/tmp:size=120m']
 for target,item in inputs.items():cmd.extend(mount(item,target))
 cmd.extend(mount(dest,'/work',False))
 cmd+=['-e','CORE_DIR=/core','-w','/work','--entrypoint','bash',IMAGE,'/work/build.sh']
 subprocess.run(cmd,check=True)
 verify_inputs(inputs,dest/'inputs.sha256')
 g='openframe_project_wrapper.gds'
 if fingerprint(dest/g)!=fingerprint(P/'gds'/g):
  raise ValueError('The GDS stream differs beyond timestamps. Investigate before using the replay.')
 print('GDS stream matches the archive after masking BGNLIB and BGNSTR dates.')
if __name__=='__main__':main()

