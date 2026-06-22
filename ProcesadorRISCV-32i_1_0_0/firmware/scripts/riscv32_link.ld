OUTPUT_ARCH(riscv)
ENTRY(_start)

MEMORY
{
  ROM (rx)  : ORIGIN = 0x00000000, LENGTH = 1K
  RAM (rw) : ORIGIN = 0x00000000, LENGTH = 4K
}

SECTIONS
{
    .text :
    {
        KEEP(*(.init))
        *(.text)
        *(.text.*)
    } > ROM
    .unsupported_data :
    {
        *(.data .data.*)
        *(.sdata .sdata.*)
        *(.rodata .rodata.*)
        *(.srodata .srodata.*)

    } > RAM

    ASSERT (
        SIZEOF(.unsupported_data) == 0,
        "ERROR: el procesador no soporta .data ni .rodata"
    )

    .bss (NOLOAD) : ALIGN (4)
    {
        __bss_start = .;
        *(.sbss .sbss.*)
        *(.bss .bss.*)
        *(COMMON)
        . = ALIGN(4);
        __bss_end = .;
    } > RAM

    __stack_top = ORIGIN(RAM) + LENGTH(RAM);

    /DISCARD/ :
    {
        *(.comment)
        *(.note*)
        *(.eh_frame*)

    }

}



