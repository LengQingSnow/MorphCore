OUTPUT_ARCH(riscv)
ENTRY(_start)
MEMORY {
  ROM (rx) : ORIGIN = 0, LENGTH = 4K
  RAM (rw) : ORIGIN = 0x10000000, LENGTH = 4K
}
SECTIONS {
  .vectors 0 : { KEEP(*(.vectors)) } >ROM
  .text 0x80 : { KEEP(*(.start)) *(.text .text.*) } >ROM
  .rodata : { *(.rodata .rodata.*) . = ALIGN(4); } >ROM
  /* First 32 bytes of RAM hold the test signature. */
  .data 0x10000020 : {
    __data_start = .; *(.data .data.* .sdata .sdata.*) . = ALIGN(4); __data_end = .;
  } >RAM AT>ROM
  __data_load = LOADADDR(.data);
  .bss (NOLOAD) : {
    __bss_start = .; *(.bss .bss.* .sbss .sbss.* COMMON) . = ALIGN(4); __bss_end = .;
  } >RAM
  __stack_top = ORIGIN(RAM) + LENGTH(RAM);
  ASSERT(__bss_end <= __stack_top - 512, "insufficient stack space")
}
