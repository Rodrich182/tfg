.section .init, "ax"
.global _start
.type _start, @function

_start:
    
    la sp, __stack_top
    la t0, __bss_start    # Dirección actual
    la t1, __bss_end      # Primera dirección fuera de .bss

clear_bss:
    bgeu t0, t1, bss_finished
    sw   zero, 0(t0)  # Escribe 4 bytes a cero
    addi t0, t0, 4    # Avanza 4 bytes
    jal  zero, clear_bss

bss_finished:
    jal ra, main
   

halt:
    jal zero, halt

.size _start, . - _start
.end