#include "npu.h"
#include "peripherals.h"
#include "../include/morphcore_map.h"

#define NPU_REG(offset) (*(volatile uint32_t *)(uintptr_t)(MC_NPU_BASE+(offset)))
#define RESULT_WORD(n) (*(volatile uint32_t *)(uintptr_t)(MC_OUTPUT_BASE+4u*(n)))

uint32_t mc_npu_reg_read(uint32_t offset) { return NPU_REG(offset); }
void mc_npu_reg_write(uint32_t offset,uint32_t value) { NPU_REG(offset)=value; }

int mc_npu_start_gemm(uint32_t input_addr,uint32_t weight_addr,uint32_t m,
                      uint32_t n,uint32_t k,uint32_t mode,uint32_t quant) {
  const uint32_t allowed = 7u | 0x30u | MC_NPU_BIAS | MC_NPU_RELU | MC_NPU_ARGMAX;
  if (!m || m>1024u || !n || n>1024u || !k || k>784u ||
      ((input_addr|weight_addr)&3u) || (mode&7u)!=MC_NPU_GEMM || (mode&~allowed) ||
      (mode&0x30u)==0x30u || ((mode&MC_NPU_ARGMAX) && m!=1u) ||
      (quant&0xffc00000u))
    return MC_IO_INVALID;
  if (NPU_REG(MC_NPU_STATUS)&MC_NPU_BUSY) return MC_IO_BUSY;
  NPU_REG(MC_NPU_MODE)=mode;
  NPU_REG(MC_NPU_INPUT)=input_addr;
  NPU_REG(MC_NPU_WEIGHT)=weight_addr;
  NPU_REG(MC_NPU_MN)=(n<<16)|m;
  NPU_REG(MC_NPU_K)=k;
  NPU_REG(MC_NPU_QUANT)=quant;
  NPU_REG(MC_NPU_CONTROL)=1;
  return MC_IO_OK;
}

int mc_npu_wait(uint32_t poll_limit) {
  while (poll_limit--) {
    uint32_t status=NPU_REG(MC_NPU_STATUS);
    if (status&MC_NPU_ERROR) return MC_IO_ERROR;
    if (status&MC_NPU_DONE) return MC_IO_OK;
  }
  return MC_IO_TIMEOUT;
}
uint32_t mc_npu_result_word(uint32_t word_index) {
  return RESULT_WORD(word_index);
}
int mc_npu_set_bias(uint32_t column,int32_t value) {
  if (column>=MC_OUTPUT_SIZE/4u) return MC_IO_INVALID;
  if (NPU_REG(MC_NPU_STATUS)&MC_NPU_BUSY) return MC_IO_BUSY;
  NPU_REG(0x7fcu-4u*column)=(uint32_t)value;
  return MC_IO_OK;
}
uint32_t mc_npu_counter(uint32_t offset) { return NPU_REG(offset); }
