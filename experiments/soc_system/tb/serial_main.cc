#include "Vmorphcore_soc.h"
#include "verilated.h"
#include <cstdint>
#include <cstdio>
#include <fstream>
#include <iterator>
#include <stdexcept>
#include <string>
#include <vector>

int main(int argc,char** argv) {
  if (argc < 3) { std::fprintf(stderr,"usage: sim boot|infer|chain|restart frame [frame...]\n"); return 2; }
  const std::string mode = argv[1];
  if (mode!="boot" && mode!="infer" && mode!="chain" && mode!="restart") return 2;
  if ((mode=="chain" && argc<4) || (mode!="chain" && argc!=3)) return 2;
  const bool infer = mode!="boot";
  std::vector<std::vector<uint8_t>> frames;
  if(infer) for(int i=2; i<argc; ++i) {
    std::ifstream f(argv[i],std::ios::binary);
    if (!f) return 2;
    frames.emplace_back(std::istreambuf_iterator<char>(f),std::istreambuf_iterator<char>());
    auto& data=frames.back();
    if (data.size()<6) return 2;
    data.resize((data.size()+31)/32*32,0);
  } else frames.emplace_back();
  FILE* out=std::fopen("uart.log","wb");
  if(!out) return 2;
  VerilatedContext ctx; ctx.commandArgs(argc,argv);
  Vmorphcore_soc soc(&ctx); soc.clk_i=0; soc.rst_ni=1; soc.uart_rx_i=1; soc.gpio_i=0x3c;
  soc.eval();ctx.timeInc(1);soc.rst_ni=0;soc.eval();
  constexpr unsigned div=32;
  int sampled=-1;
  uint8_t byte=0;
  uint64_t sample_clock=0, send_start=0;
  size_t sent=0, permitted=0;
  std::string line;
  bool passed=false, boot=false;
  uint64_t c=0, release_reset=5;
  size_t frame_index=0;
  bool restarted=false;
  for(;c < (infer ? (frames.size()+1)*160000000ULL : 3000000ULL);++c) {
    const auto& frame=frames.at(frame_index);
    if (mode=="restart" && !restarted && sent>=9000) {
      std::printf("[%llu] TEST reset during UART transfer after %zu bytes\n",(unsigned long long)c,sent);
      restarted=true; release_reset=c+5; boot=false;
      sampled=-1; sent=0; permitted=0; line.clear();
    }
    soc.clk_i=0; soc.rst_ni=c>=release_reset;
    if(sent<permitted && c>=send_start) {
      unsigned bit=(c-send_start)/div;
      if(bit==10) { ++sent; send_start=c; bit=0; }
      soc.uart_rx_i=(sent==permitted || bit==9) ? 1 : bit==0 ? 0 : (frame.at(sent)>>(bit-1))&1;
    } else soc.uart_rx_i=1;
    soc.eval();
    if(soc.rst_ni) {
      if(sampled<0 && !soc.uart_tx_o) {
        sample_clock=c+div/2; sampled=0; byte=0;
      } else if(sampled>=0 && c==sample_clock) {
        if(sampled==0 && soc.uart_tx_o) throw std::runtime_error("invalid UART start bit");
        if(sampled>=1 && sampled<=8) byte|=soc.uart_tx_o<<(sampled-1);
        if(sampled==9) {
          if(!soc.uart_tx_o) throw std::runtime_error("invalid UART stop bit");
          if(byte==0xe1) {
            if(!infer || sent!=permitted || permitted+32>frame.size())
              throw std::runtime_error("unexpected flow-control credit");
            permitted+=32; send_start=c+2*div;
          } else {
            std::fputc(byte,out);
            if(byte=='\n') {
              std::fflush(out); std::printf("[%llu] %s\n",(unsigned long long)c,line.c_str());
              if(line=="BOOT OK") {boot=true; if(!infer) passed=true;}
              if(line=="INFER OK") {
                if(!boot || !infer || sent!=frame.size()) throw std::runtime_error("early inference completion");
                if(frame_index+1==frames.size()) passed=mode!="restart" || restarted;
                else { ++frame_index; sent=0; permitted=0; }
              }
              if(line.rfind("FAIL ",0)==0) throw std::runtime_error(line);
              line.clear();
            } else line.push_back(byte);
          }
          sampled=-1;
        } else { sampled++; sample_clock+=div; }
      }
    }
    ctx.timeInc(1);soc.clk_i=1;soc.eval();ctx.timeInc(1);
    if(passed) break;
  }
  soc.final();std::fclose(out);
  std::printf("cycles=%llu serial_input_bytes=%zu incl_padding=%zu PASS=%d\n",(unsigned long long)c,sent,frames.at(frame_index).size(),passed);
  return passed?0:1;
}
