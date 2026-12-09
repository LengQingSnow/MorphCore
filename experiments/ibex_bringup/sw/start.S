  .section .vectors,"ax"
  j trap_entry
  .section .start,"ax"
  .globl _start
_start:
  la sp, __stack_top
  li t0, 1
  csrw mtvec, t0
  la t0, __data_load
  la t1, __data_start
  la t2, __data_end
1: bgeu t1, t2, 2f
  lw t3, 0(t0)
  sw t3, 0(t1)
  addi t0, t0, 4
  addi t1, t1, 4
  j 1b
2: la t1, __bss_start
  la t2, __bss_end
3: bgeu t1, t2, 4f
  sw zero, 0(t1)
  addi t1, t1, 4
  j 3b
4: call hello_main
  bnez a0, finish
  li t0, 7
  li t1, 8
  .globl branch_taken, branch_skipped, branch_not_taken
branch_taken:
  bltu t0, t1, branch_not_taken
branch_skipped:
  li a0, 3
  j finish
branch_not_taken:
  beq t0, t1, branch_skipped
  .globl ecall_site, after_ecall
ecall_site:
  ecall
after_ecall:
  li t0, 0x10000000
  lw t1, 4(t0)
  li t2, 11
  bne t1, t2, trap_fail
  lw t1, 8(t0)
  la t2, ecall_site
  bne t1, t2, trap_fail
  li a0, 0
finish:
  li t0, 0x20000004
  sw a0, 0(t0)
5: j 5b

  .globl trap_entry, trap_return
trap_entry:
  csrr t1, mcause
  li t0, 0x10000000
  sw t1, 4(t0)
  li t2, 11
  bne t1, t2, trap_fail
  csrr t1, mepc
  sw t1, 8(t0)
  la t2, ecall_site
  bne t1, t2, trap_fail
  addi t1, t1, 4
  csrw mepc, t1
trap_return:
  mret
trap_fail:
  li a0, 4
  j finish
