#include "soc.h"
#define POLLS 2000000u
uint32_t staging[DMA_STAGING_WORDS];
static volatile uint32_t timer_seen, irq_seen, expected_cause, fault_count;
void put_byte(uint8_t c) { if (mc_uart_write(c,POLLS)) { mc_gpio_write(0xee); for (;;) {} } }
void put_text(const char *s) { while(*s) put_byte(*s++); }
void put_hex(uint32_t n) {
  static const char hex[]="0123456789abcdef";
  for (int i=28;i>=0;i-=4) put_byte(hex[(n>>i)&15]);
}
void fail(uint32_t code) {
  put_text("FAIL "); put_hex(code); put_byte('\n'); mc_gpio_write(0xee); for (;;) {}
}
void copy_words(uint32_t from,uint32_t to,uint32_t n) {
  if(mc_dma_start(from,to,n) || mc_dma_wait(POLLS)) fail(0xd1);
}
__attribute__((interrupt("machine"))) void machine_trap(void) {
  uint32_t cause,pc;
  __asm__ volatile("csrr %0,mcause":"=r"(cause));
  if(cause==0x80000007u) { mc_timer_stop(); mc_timer_ack(); timer_seen++; return; }
  if(cause==0x8000000bu) { uint32_t bits=mc_irq_pending(); irq_seen|=bits; mc_irq_clear(bits); return; }
  if(expected_cause && cause==expected_cause) {
    __asm__ volatile("csrr %0,mepc":"=r"(pc));
    pc+=4; __asm__ volatile("csrw mepc,%0"::"r"(pc)); expected_cause=0; fault_count++; return;
  }
  fail(0xf0000000u|cause);
}
static void bad_load(uint32_t a) {
  expected_cause=5;
  __asm__ volatile(".option push\n.option norvc\nlw zero,0(%0)\n.option pop"::"r"(a):"memory");
  if(expected_cause) fail(0xf5);
}
static void dot_check(unsigned mode,uint32_t term,int32_t result) {
  uint32_t dot=MC_NPU_BASE+0x100;
  WORD(dot)=mode; WORD(dot+4)=term;
  while(WORD(dot+8)&1u) {}
  if(WORD(dot+12)!=(uint32_t)result || WORD(dot+16)!=(result<0 ? ~0u:0) || WORD(dot+20)!=1) fail(0x40+mode);
}
static void boot_test(void) {
  // A is 2x3. Each word holds up to four rows. B is 3x5, tiled in groups of four columns.
  static const uint32_t a[]={0x0000fc01,0x000005fe,0x00000603};
  static const uint32_t b[]={0x04fd0201,0x000100ff,0x01030102,0x00000005,0x000000fe,0x00000001};
  static const int av[2][3]={{1,-2,3},{-4,5,6}};
  static const int bv[3][5]={{1,2,-3,4,5},{-1,0,1,0,-2},{2,1,3,1,1}};
  mc_gpio_write(0x51);
  put_text("GPIO "); put_hex(mc_gpio_read()); put_byte('\n');
  uintptr_t ram=(uintptr_t)staging;
  staging[0]=0x11223344;
  ((volatile uint8_t*)staging)[1]=0xa5; ((volatile uint16_t*)staging)[1]=0xbeef;
  if(staging[0]!=0xbeefa544u) fail(1);
  // Test both mapped window boundaries and holes. The individual faulting instruction is fixed at 4 bytes.
  bad_load(MC_RAM_BASE+MC_RAM_SIZE); bad_load(MC_ACT_BASE+MC_ACT_SIZE);
  bad_load(MC_WEIGHT_BASE+MC_WEIGHT_SIZE); bad_load(MC_OUTPUT_BASE+MC_OUTPUT_SIZE);
  bad_load(MC_NPU_BASE+0x38); bad_load(MC_UART_BASE+MC_UART_SIZE);
  expected_cause=2; __asm__ volatile(".word 0xffffffff":::"memory");
  if(expected_cause || fault_count!=7) fail(2);
  __asm__ volatile("csrs mie,%0"::"r"(0x880u)); __asm__ volatile("csrsi mstatus,8");
  mc_timer_arm(256);
  for(unsigned t=0;!timer_seen && t<10000;t++) __asm__ volatile("nop");
  if(timer_seen!=1) fail(3);
  mc_irq_clear(7); mc_irq_enable(MC_IRQ_DMA_DONE|MC_IRQ_NPU_DONE);
  for(int i=0;i<3;i++) staging[i]=a[i];
  copy_words(ram,MC_ACT_BASE,3);
  for(int i=0;i<6;i++) staging[i]=b[i];
  copy_words(ram,MC_WEIGHT_BASE,6);
  if (!(irq_seen&MC_IRQ_DMA_DONE) || WORD(MC_ACT_BASE+8)!=a[2]) fail(4);
  if(mc_npu_start_gemm(MC_ACT_BASE,MC_WEIGHT_BASE,2,5,3,MC_NPU_GEMM|MC_NPU_OUT_INT8,1)) fail(5);
  // CPU does independent useful work after START while the accelerator runs.
  volatile uint32_t checksum=0;
  for(unsigned j=0;j<16;j++) checksum+=j;
  if(checksum!=120 || mc_npu_wait(POLLS)) fail(6);
  put_text("GEMM");
  for(int row=0;row<2;row++) for(int col=0;col<5;col++) {
    int gold=0;
    for(int j=0;j<3;j++) gold+=av[row][j]*bv[j][col];
    int value=(int8_t)(mc_npu_result_word(row*2+col/4)>>(8*(col%4)));
    if(value!=gold) fail(0x100+row*5+col);
    put_byte(' '); put_hex((uint32_t)value);
  }
  put_byte('\n');
  if(!(irq_seen&MC_IRQ_NPU_DONE) || mc_npu_counter(MC_NPU_GEMM_MACS)!=30) fail(7);
  dot_check(0,0x1111f321u,5); dot_check(1,0x0009ff80u,-1152);
  dot_check(2,0xfffe7fffu,-65534);
  mc_irq_enable(0); mc_irq_clear(7);
  put_text("BOOT OK\n");
}
int main(void) {
  if(mc_uart_set_divisor(32)) for (;;) {}
  boot_test();
  for(;;) inference();
}
