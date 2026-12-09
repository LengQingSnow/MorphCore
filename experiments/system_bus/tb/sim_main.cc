#include "Vmorphcore_bus_sim.h"
#include "verilated.h"
#include <array>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <stdexcept>

struct Transfer { unsigned src, dst, words; bool error; };
constexpr unsigned RAM = 0x10000000, IO = 0x20000000;
constexpr std::array<Transfer,5> transfers = {{
  {0x80, RAM+0x400, 64, false}, {RAM+0x400, RAM+0x600, 64, false},
  {0x70000000, RAM+0x800, 1, true}, {RAM+0x400, IO+8, 1, true},
  {RAM+0x400, RAM+0x800, 1, false}
}};

int main(int argc, char **argv) {
  if (argc != 4) return 2;
  const bool faults = std::strcmp(argv[2],"faults")==0;
  const bool slow = std::strcmp(argv[3],"slow")==0;
  VerilatedContext ctx;
  ctx.commandArgs(argc,argv);
  Vmorphcore_bus_sim dut(&ctx);
  FILE *log = std::fopen("bus.log","w"), *console = std::fopen("console.log","wb");
  if (!log || !console) return 2;
  dut.grant_delay_i = slow ? 2 : 0;
  dut.rsp_delay_i = slow ? 3 : 0;
  dut.dma_start_i=0;
  dut.src_i=0; dut.dst_i=0; dut.words_i=0;
  dut.inspect_i=0;
  dut.clk_i=0; dut.rst_ni=1; dut.eval();
  ctx.timeInc(1); dut.rst_ni=0; dut.eval();
  size_t command=0;
  bool active=false, exit_pending=false, cpu_done=false, complete=false;
  unsigned exit_code=~0u;
  for (unsigned c=0; c<100000; ++c) {
    dut.clk_i=0; dut.rst_ni=c>=5; dut.dma_start_i=0; dut.eval();
    if (dut.rst_ni) {
      if (active && dut.dma_ready_o) {
        bool ok=transfers[command].error ? (dut.dma_error_o && !dut.dma_done_o)
                                         : (dut.dma_done_o && !dut.dma_error_o);
        if (!ok) throw std::runtime_error("DMA status mismatch");
        std::fprintf(log,"%u DMA %zu %u\n",c,command,unsigned(dut.dma_error_o));
        active=false; ++command;
      }
      if (!faults && !active && command<transfers.size() && dut.dma_ready_o) {
        const auto& t=transfers[command];
        dut.src_i=t.src; dut.dst_i=t.dst; dut.words_i=t.words;
        dut.dma_start_i=1; active=true; dut.eval();
      }
      for (int h=0;h<3;++h) {
        if ((dut.hgnt>>h)&1)
          std::fprintf(log,"%u H %d %x %u %08x %x %08x\n",c,h,unsigned(dut.hreq),
                       unsigned((dut.hwe>>h)&1),dut.haddr[h],unsigned((dut.hbe>>(4*h))&15),dut.hwdata[h]);
        if ((dut.hvalid>>h)&1)
          std::fprintf(log,"%u R %d %u %08x\n",c,h,unsigned((dut.herr>>h)&1),dut.hrdata[h]);
      }
      if (dut.dreq)
        std::fprintf(log,"%u D %x %x %u %08x %x %08x\n",c,unsigned(dut.dreq),unsigned(dut.dgnt),
                     unsigned(dut.dwe),unsigned(dut.daddr),unsigned(dut.dbe),unsigned(dut.dwdata));
      if ((dut.hreq&6)==6 && (dut.haddr[1]>>12)==(RAM>>12) && (dut.haddr[2]>>12)==(RAM>>12))
        std::fprintf(log,"%u RAM_CONTENTION %08x %08x\n",c,dut.haddr[1],dut.haddr[2]);
      if (dut.tx_o) std::fputc(dut.dwdata&255,console);
      if (dut.exit_o) { exit_pending=true; exit_code=dut.dwdata; }
      if (exit_pending && (dut.hvalid&2)) {
        if ((dut.herr&2) || exit_code) throw std::runtime_error("CPU exit indicated failure");
        cpu_done=true; exit_pending=false;
      }
      complete = cpu_done && (faults || command==transfers.size()) && dut.hvalid;
    }
    ctx.timeInc(1); dut.clk_i=1; dut.eval(); ctx.timeInc(1);
    if (complete) break;
  }
  if (!complete) throw std::runtime_error("simulation watchdog");
  if (!faults) {
    FILE *dump=std::fopen("dma-ram.hex","w");
    if (!dump) return 2;
    for (auto base : {0x400,0x600,0x800}) {
      int words=base==0x800 ? 1 : 64;
      for (int n=0;n<words;++n) {
        dut.inspect_i=base/4+n; dut.eval();
        std::fprintf(dump,"%08x %08x\n",RAM+base+4*n,unsigned(dut.ram_word_o));
      }
    }
    std::fclose(dump);
  }
  dut.final(); std::fclose(console); std::fclose(log);
  return 0;
}
