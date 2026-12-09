#ifndef MORPHCORE_NPU_H
#define MORPHCORE_NPU_H
#include <stdint.h>

/* All enumerated register offsets are byte offsets from the NPU base. */
enum {
  MC_NPU_CONTROL=0x000, MC_NPU_STATUS=0x004, MC_NPU_MODE=0x008,
  MC_NPU_INPUT=0x00c, MC_NPU_WEIGHT=0x010, MC_NPU_MN=0x014, MC_NPU_K=0x018,
  MC_NPU_CNN_HW=0x01c, MC_NPU_CHANNELS=0x020, MC_NPU_QUANT=0x024,
  MC_NPU_RESULT_DIMS=0x028, MC_NPU_CLASS=0x02c,
  MC_NPU_TOTAL_CYCLES=0x200, MC_NPU_BUSY_CYCLES=0x204, MC_NPU_MEMORY_WAIT=0x208,
  MC_NPU_GEMM_MACS=0x20c, MC_NPU_DMA_BYTES=0x210, MC_NPU_BUS_WAIT=0x214,
  MC_NPU_SUCCESSFUL_JOBS=0x218, MC_NPU_FAILED_JOBS=0x21c
};
enum {
  MC_NPU_BUSY=1, MC_NPU_DONE=2, MC_NPU_ERROR=4,
  MC_NPU_GEMM=4, MC_NPU_OUT_INT4=0x00, MC_NPU_OUT_INT8=0x10,
  MC_NPU_OUT_INT16=0x20, MC_NPU_BIAS=0x100, MC_NPU_RELU=0x200, MC_NPU_ARGMAX=0x1000
};
uint32_t mc_npu_reg_read(uint32_t offset);
void mc_npu_reg_write(uint32_t offset,uint32_t value);
int mc_npu_start_gemm(uint32_t input_addr,uint32_t weight_addr,uint32_t m,
                      uint32_t n,uint32_t k,uint32_t mode,uint32_t quant);
int mc_npu_wait(uint32_t poll_limit);
uint32_t mc_npu_result_word(uint32_t word_index);
int mc_npu_set_bias(uint32_t column,int32_t value);
uint32_t mc_npu_counter(uint32_t offset);
#endif
