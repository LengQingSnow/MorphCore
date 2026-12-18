#include "soc.h"

enum { I4=0, I8=1, I16=2, MIXED=3, BLOCK=32 };
static uint8_t block[BLOCK];
static unsigned pos=BLOCK;
static int16_t hidden[32], scores[10];

// One credit grants exactly 32 bytes, padded at the end of each inference packet.
// The host waits for the next credit while the CPU and NPU are busy.
static uint8_t stream_byte(void) {
  if(pos==BLOCK) {
    put_byte(0xe1);
    for(unsigned j=0;j<BLOCK;j++) {
      uint32_t status;
      do { status=WORD(MC_UART_BASE+8); } while(!(status&2u));
      if(status&12u) fail(0x81);
      block[j]=(uint8_t)WORD(MC_UART_BASE+4);
    }
    pos=0;
  }
  return block[pos++];
}
static int16_t input_value(int prec) {
  uint16_t lo=stream_byte();
  if(prec==I16) return (int16_t)(lo | ((uint16_t)stream_byte()<<8));
  return (int8_t)lo;
}
static int16_t requant(int64_t x,int shift,int prec,int relu) {
  if(relu && x<0) return 0;
  uint64_t mag=x<0 ? (uint64_t)-x : (uint64_t)x;
  if(shift) mag=(mag+(UINT64_C(1)<<(shift-1)))>>shift;
  unsigned half=prec==I4 ? 8 : prec==I8 ? 128 : 32768;
  unsigned max=half-(x>=0);
  int y=mag>max ? (int)max : (int)mag;
  return (int16_t)(x<0 ? -y:y);
}
static int16_t read_lane(unsigned lane,int precision) {
  unsigned bits=precision==I4?4:precision==I8?8:16;
  unsigned per=32/bits, mask=(1u<<bits)-1;
  unsigned v=(mc_npu_result_word(lane/per)>>(bits*(lane%per)))&mask;
  return (int16_t)((int)(v^(1u<<(bits-1)))-(int)(1u<<(bits-1)));
}
static void array_layer(int k,int n,int outprec,int shift,int relu,int16_t *out) {
  for(int j=0;j<n;j+=4) {
    for(int i=0;i<k;i++) {
      uint32_t w=0;
      for(unsigned lane=0;lane<4;lane++) w|=(uint32_t)stream_byte()<<(lane*8);
      staging[i]=w;
    }
    copy_words((uintptr_t)staging,MC_WEIGHT_BASE,(uint32_t)k);
    int cols=n-j<4 ? n-j:4;
    uint32_t mode=MC_NPU_GEMM|((uint32_t)outprec<<4)|(relu ? MC_NPU_RELU : 0);
    if(mc_npu_start_gemm(MC_ACT_BASE,MC_WEIGHT_BASE,1,cols,k,mode,1u|((uint32_t)shift<<16))
       || mc_npu_wait(2000000u)) fail(0x82);
    for(int c=0;c<cols;c++) out[j+c]=read_lane((unsigned)c,outprec);
  }
}
static void dot_layer(int k,int n,int inprec,int outprec,int shift,int relu,int16_t *out) {
  const uint32_t dot=MC_NPU_BASE+0x100;
  for(int j=0;j<n;j++) {
    WORD(dot)=inprec;
    for(int i=0;i<k;) {
      uint32_t a=0,b=0;
      if(inprec==I4) {
        for(int lane=0;lane<4 && i<k;lane++,i++) {
          a|=(WORD(MC_ACT_BASE+4*i)&15u)<<(4*lane);
          b|=((uint32_t)input_value(I4)&15u)<<(4*lane);
        }
      } else {
        a=WORD(MC_ACT_BASE+4*i++)&65535u;
        b=(uint16_t)input_value(inprec);
      }
      while(WORD(dot+8)&1u) {}
      WORD(dot+4)=a | (b<<16);
    }
    while(WORD(dot+8)&1u) {}
    uint64_t low=WORD(dot+12);
    uint64_t high=WORD(dot+16);
    out[j]=requant((int64_t)((high<<32)|low),shift,outprec,relu);
  }
}
static void print_values(const char *label,const int16_t *vec,int n) {
  put_text(label);
  for(int i=0;i<n;i++) { put_byte(' '); put_hex((uint32_t)(int32_t)vec[i]); }
  put_byte('\n');
}
void inference(void) {
  pos=BLOCK;
  if(stream_byte()!='M'||stream_byte()!='C'||stream_byte()!=1) fail(0x83);
  int mode=stream_byte(), s1=stream_byte(), s2=stream_byte();
  if(mode>MIXED || s1>31 || s2>31) fail(0x84);
  int l1=mode==MIXED?I8:mode, l2=mode==MIXED?I4:mode;
  static const uint32_t offsets[]={MC_NPU_TOTAL_CYCLES,MC_NPU_BUSY_CYCLES,MC_NPU_MEMORY_WAIT,
    MC_NPU_GEMM_MACS,MC_NPU_DMA_BYTES,MC_NPU_BUS_WAIT};
  uint32_t start[6],delta[6];
  for(int n=0;n<6;n++) start[n]=mc_npu_counter(offsets[n]);
  for(int i=0;i<784;i++) WORD(MC_ACT_BASE+4*i)=(uint16_t)input_value(l1);
  if(l1==I8) array_layer(784,32,l2,s1,1,hidden);
  else dot_layer(784,32,l1,l2,s1,1,hidden);
  for(int i=0;i<32;i++) WORD(MC_ACT_BASE+4*i)=(uint16_t)hidden[i];
  if(l2==I8) array_layer(32,10,I16,s2,0,scores);
  else dot_layer(32,10,l2,I16,s2,0,scores);
  for(int n=0;n<6;n++) delta[n]=mc_npu_counter(offsets[n])-start[n];
  int best=0;
  for(int i=1;i<10;i++) if(scores[i]>scores[best]) best=i;
  print_values("HIDDEN",hidden,32); print_values("SCORES",scores,10);
  put_text("CLASS "); put_hex((uint32_t)best); put_text("\nMETRICS");
  for(int i=0;i<6;i++) { put_byte(' '); put_hex(delta[i]); }
  put_text("\nINFER OK\n");
}
