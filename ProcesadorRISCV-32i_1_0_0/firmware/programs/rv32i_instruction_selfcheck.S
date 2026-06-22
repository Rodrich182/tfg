.section .text
.globl main
.type main, @function

.macro WRITE_LED imm4
    addi x5, x0, \imm4
    sw   x5, 0(x27)
.endm

main:
    lui  x27, 0x1
    addi x28, x0, 128
    addi x23, x0, 2000

    fence

    addi x5,  x0, 5
    addi x6,  x0, 12
    addi x7,  x0, -3
    addi x8,  x0, 1

    lui  x9,  0x12345
    lui  x12, 0x12345
    bne  x9,  x12, fail_1

    add  x11, x5, x6
    addi x12, x0, 17
    bne  x11, x12, fail_1

    sub  x11, x6, x5
    addi x12, x0, 7
    bne  x11, x12, fail_1

    sll  x11, x8, x5
    addi x12, x0, 32
    bne  x11, x12, fail_1

    slt  x11, x7, x5
    addi x12, x0, 1
    bne  x11, x12, fail_1

    sltu x11, x5, x7
    addi x12, x0, 1
    bne  x11, x12, fail_1

    xor  x11, x5, x6
    addi x12, x0, 9
    bne  x11, x12, fail_1

    srl  x11, x6, x8
    addi x12, x0, 6
    bne  x11, x12, fail_1

    sra  x11, x7, x8
    addi x12, x0, -2
    bne  x11, x12, fail_1

    or   x11, x5, x6
    addi x12, x0, 13
    bne  x11, x12, fail_1

    and  x11, x5, x6
    addi x12, x0, 4
    bne  x11, x12, fail_1

    slti x11, x7, 0
    addi x12, x0, 1
    bne  x11, x12, fail_1

    sltiu x11, x5, 10
    addi x12, x0, 1
    bne  x11, x12, fail_1

    xori x11, x5, 15
    addi x12, x0, 10
    bne  x11, x12, fail_1

    ori  x11, x5, 48
    addi x12, x0, 53
    bne  x11, x12, fail_1

    andi x11, x6, 7
    addi x12, x0, 4
    bne  x11, x12, fail_1

    slli x11, x8, 3
    addi x12, x0, 8
    bne  x11, x12, fail_1

    srli x11, x6, 1
    addi x12, x0, 6
    bne  x11, x12, fail_1

    srai x11, x7, 1
    addi x12, x0, -2
    bne  x11, x12, fail_1

    auipc x10, 0
    jal   x1, auipc_delta

auipc_delta:
    sub  x11, x1, x10
    addi x12, x0, 8
    bne  x11, x12, fail_1

    WRITE_LED 1
    jal x1, delay

    addi x30, x0, -128
    sb   x30, 0(x28)
    lb   x31, 0(x28)
    bne  x31, x30, fail_2

    lbu  x31, 0(x28)
    addi x12, x0, 128
    bne  x31, x12, fail_2

    lui  x30, 0x00002
    ori  x30, x30, 0x345
    sh   x30, 2(x28)
    lh   x31, 2(x28)
    bne  x31, x30, fail_2

    lhu  x31, 2(x28)
    bne  x31, x30, fail_2

    lui  x30, 0x12345
    ori  x30, x30, 0x678
    sw   x30, 4(x28)
    lw   x31, 4(x28)
    bne  x31, x30, fail_2

    WRITE_LED 2
    jal x1, delay

    addi x5, x0, 7
    addi x6, x0, 7
    beq  x5, x6, beq_ok
    jal  x0, fail_3

beq_ok:
    addi x6, x0, 9
    bne  x5, x6, bne_ok
    jal  x0, fail_3

bne_ok:
    addi x7, x0, -1
    addi x8, x0, 1
    blt  x7, x8, blt_ok
    jal  x0, fail_3

blt_ok:
    bge  x8, x7, bge_ok
    jal  x0, fail_3

bge_ok:
    bltu x8, x7, bltu_ok
    jal  x0, fail_3

bltu_ok:
    bgeu x7, x8, bgeu_ok
    jal  x0, fail_3

bgeu_ok:
    WRITE_LED 3
    jal x1, delay

    addi x16, x0, 0
    jal  x1, jalr_target

after_jalr:
    addi x12, x0, 1
    bne  x16, x12, fail_4

    WRITE_LED 4
    jal x1, delay

pass:
    WRITE_LED 15
    jal x0, pass

jalr_target:
    addi x16, x0, 1
    jalr x0, 0(x1)

delay:
    addi x24, x0, 0
delay_loop:
    addi x24, x24, 1
    blt  x24, x23, delay_loop
    jalr x0, 0(x1)

fail_1:
    WRITE_LED 9
    jal x0, fail_1

fail_2:
    WRITE_LED 10
    jal x0, fail_2

fail_3:
    WRITE_LED 11
    jal x0, fail_3

fail_4:
    WRITE_LED 12
    jal x0, fail_4

.size main, . - main
