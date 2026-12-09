/* Platform glue for the upstream riscv-tests programs in Ibex's vendor tree. */
#ifndef MORPHCORE_RISCV_TEST_H
#define MORPHCORE_RISCV_TEST_H
#define TESTNUM gp
#define RVTEST_RV32U
#define RVTEST_CODE_BEGIN .text; .balign 4; .globl isa_test_entry; isa_test_entry:
#define RVTEST_CODE_END
#define RVTEST_DATA_BEGIN .balign 4;
#define RVTEST_DATA_END
#define RVTEST_PASS li t5,0x20000004; sw zero,0(t5); 1: j 1b;
#define RVTEST_FAIL li t5,0x20000004; slli t6,TESTNUM,1; ori t6,t6,1; sw t6,0(t5); 1: j 1b;
#endif
