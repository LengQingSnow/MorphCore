"""Extend the released UART host by adding a passive monitor during the first inference GEMM."""
from pathlib import Path
src=Path('/project/experiments/soc_system/tb/serial_main.cc').read_text().replace('Vmorphcore_soc','Vsoc_ab_probe')
def replace_once(s,old,new):
    if s.count(old)!=1: raise ValueError(old)
    return s.replace(old,new)
src=replace_once(src,'#include "verilated.h"','#include "verilated.h"\n#include "verilated_saif_c.h"')
src=replace_once(src,'ctx.commandArgs(argc,argv);','ctx.commandArgs(argc,argv); ctx.traceEverOn(true);')
src=replace_once(src,'  soc.eval();ctx.timeInc(1);', '''VerilatedSaifC activity; soc.trace(&activity,99); activity.set_time_resolution("1ns");
  const bool full_frame = std::getenv("MORPHCORE_FRAME_SAIF") != nullptr;
  bool capturing=false, captured=false;
  uint64_t begin_cycle=0;
  soc.eval();ctx.timeInc(1);''')
src=replace_once(src,'    if(soc.rst_ni) {','''    if(infer && boot && !captured && !capturing && (full_frame || soc.npu_busy_o)) {
      activity.open(full_frame ? "frame.saif" : "gemm.saif"); begin_cycle=c; capturing=true;
    }
    if(capturing) {
      activity.dump(10*(c-begin_cycle));
      if(!full_frame && !soc.npu_busy_o) {
        activity.close(); capturing=false; captured=true;
        std::printf("SAIF_FIRST_GEMM begin=%llu end=%llu clocks=%llu\\n",
          (unsigned long long)begin_cycle,(unsigned long long)c,(unsigned long long)(c-begin_cycle));
      }
    }
    if(soc.rst_ni) {''')
src=replace_once(src,'soc.clk_i=1;soc.eval();ctx.timeInc(1);','''soc.clk_i=1;soc.eval();ctx.timeInc(1);
    if(capturing) activity.dump(10*(c-begin_cycle)+5);''')
src=replace_once(src,'  soc.final();','  if(infer && !captured) return 3;\n  soc.final();')
src=replace_once(src,'    if(passed) break;','''    if(passed) {
      if(capturing && full_frame) {
        activity.dump(10*(c+1-begin_cycle)); activity.close(); captured=true;
        std::printf("SAIF_FRAME begin=%llu end_exclusive=%llu clocks=%llu\\n",
          (unsigned long long)begin_cycle,(unsigned long long)(c+1),
          (unsigned long long)(c+1-begin_cycle));
      }
      break;
    }''')
Path('/work/serial_trace.cc').write_text(src)
