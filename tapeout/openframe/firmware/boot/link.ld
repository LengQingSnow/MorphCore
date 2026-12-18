OUTPUT_ARCH(riscv)
ENTRY(_start)
INCLUDE memory.ld
SECTIONS {
  .vectors 0 : { KEEP(*(.vectors)) } > ROM
  .text 0x80 : { KEEP(*(.start)) *(.text .text.*) } > ROM
  .rodata : { *(.rodata .rodata.*) . = ALIGN(4); } > ROM
  .data : { __data_start = .; *(.data .data.* .sdata .sdata.*) . = ALIGN(4); __data_end = .; } > RAM AT>ROM
  __data_load = LOADADDR(.data);
  .bss (NOLOAD) : { __bss_start = .; *(.bss .bss.* .sbss .sbss.* COMMON) . = ALIGN(4); __bss_end = .; } > RAM
  __stack_top = ORIGIN(RAM) + LENGTH(RAM);
  ASSERT(__bss_end + 512 <= __stack_top, "less than 512 bytes of stack")
}
