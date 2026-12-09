#include "Visa_soc.h"
#include "verilated.h"
#include <cstdio>
int main(int argc,char** argv) {
  VerilatedContext ctx; ctx.commandArgs(argc,argv);
  Visa_soc dut(&ctx);
  dut.clk_i=0; dut.rst_ni=1; dut.eval(); ctx.timeInc(1);
  dut.rst_ni=0; dut.eval();
  for(unsigned cycle=0;cycle<300000 && !ctx.gotFinish();cycle++) {
    dut.clk_i=0; dut.rst_ni=cycle>=5; dut.eval(); ctx.timeInc(1);
    dut.clk_i=1; dut.eval(); ctx.timeInc(1);
    if(dut.done_o) {
      std::printf("SIM_EXIT=%u cycles=%u\n",dut.result_o,cycle);
      dut.final(); return dut.result_o!=0;
    }
  }
  std::puts("TIMEOUT"); dut.final(); return 2;
}
