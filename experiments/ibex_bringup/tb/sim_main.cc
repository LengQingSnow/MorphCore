#include "Vmorphcore_ibex_minimal.h"
#include "verilated.h"
#include <cstdio>
#include <cstdint>

int main(int argc, char** argv) {
  VerilatedContext context;
  context.commandArgs(argc, argv);
  Vmorphcore_ibex_minimal dut(&context);
  FILE* bus = std::fopen("bus.log", "w");
  FILE* console = std::fopen("console.log", "wb");
  if (!bus || !console) return 1;
  // Supply a real falling reset edge to sequential logic behind the CPU clock gate.
  dut.clk_i = 0;
  dut.rst_ni = 1;
  dut.eval();
  context.timeInc(1);
  dut.rst_ni = 0;
  dut.eval();
  bool pending = false, pending_exit = false;
  uint32_t exit_code = 0;
  int result = 1;
  unsigned retire_until = 0;
  for (unsigned cycle = 0; cycle < 50000 && !context.gotFinish(); ++cycle) {
    dut.rst_ni = cycle >= 5;
    dut.clk_i = 0;
    dut.eval();
    if (dut.rst_ni) {
      if (bool(dut.data_valid_o) != pending || dut.data_err_o) {
        result = 1;
        std::fprintf(stderr, "unexpected data response at cycle %u\n", cycle);
        break;
      }
      if (pending) {
        std::fprintf(bus, "%u RSP %08x\n", cycle, unsigned(dut.data_rdata_o));
        if (pending_exit) {
          std::printf("SIM_EXIT=%u cycle=%u\n", exit_code, cycle);
          result = exit_code == 0 ? 0 : 1;
          retire_until = cycle + 2;
        }
      }
      if (dut.fetch_o) std::fprintf(bus, "%u IF %08x\n", cycle, unsigned(dut.pc_o));
      pending = dut.data_req_o;
      pending_exit = false;
      if (pending) {
        std::fprintf(bus, "%u %s %08x %x %08x\n", cycle, dut.data_we_o ? "WR" : "RD",
                     unsigned(dut.data_addr_o), unsigned(dut.data_be_o), unsigned(dut.data_wdata_o));
        if (dut.data_we_o && dut.data_addr_o == 0x20000000 && (dut.data_be_o & 1))
          std::fputc(dut.data_wdata_o & 0xff, console);
        if (dut.data_we_o && dut.data_addr_o == 0x20000004 && dut.data_be_o == 15) {
          pending_exit = true;
          exit_code = dut.data_wdata_o;
        }
      }
    }
    context.timeInc(1);
    dut.clk_i = 1;
    dut.eval();
    context.timeInc(1);
    if (retire_until && cycle >= retire_until) break;
  }
  dut.final();
  std::fclose(bus);
  std::fclose(console);
  if (result) std::fprintf(stderr, "firmware failure, bus error or watchdog\n");
  return result;
}
