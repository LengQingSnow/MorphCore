  .section .vectors,"ax"
  j handler
  .section .start,"ax"
  .globl _start
_start:
  li s2, 0
  li s0, 5
  la s1, load_return
  li t0, 0x70000000
load_fault:
  lw t1, 0(t0)
  j fail
load_return:
  li s0, 7
  la s1, store_return
  li t0, 0x20000008
store_fault:
  sw zero, 0(t0)
  j fail
store_return:
  li s0, 1
  la s1, fetch_return
  li t0, 0x70000000
  jr t0
fetch_return:
  li t0, 3
  bne s2, t0, fail
  li t0, 0x20000004
  sw zero, 0(t0)
1: j 1b
handler:
  csrr t0, mcause
  bne t0, s0, fail
  csrr t0, mepc
  li t1, 1
  beq s0, t1, check_fetch
  li t1, 5
  beq s0, t1, check_load
  la t1, store_fault
  j check_pc
check_load:
  la t1, load_fault
  j check_pc
check_fetch:
  li t1, 0x70000000
check_pc:
  bne t0, t1, fail
  addi s2, s2, 1
  csrw mepc, s1
  mret
fail:
  li t0, 0x20000004
  li t1, 1
  sw t1, 0(t0)
2: j 2b
