.macro safe_ld rd, addr
    .insn i 0x5b, 3, \rd, \addr
.endm

.section .rodata
fmt_cycles:
    .string "cycles: %lu\n"

.section .data
.align 3
dummy:
    .fill 21, 8, 0

.section .text
.globl main

main:
    addi sp, sp, -16
    sd   ra, 8(sp)

    # set up pointer chain: dummy[i] = address of dummy[i+1]
    la   a4, dummy
    li   a3, 0
setup_loop:
    mv   a2, a4
    addi a2, a2, 8
    sd   a2, 0(a4)
    addi a4, a4, 8
    addi a3, a3, 1
    li   a2, 20
    blt  a3, a2, setup_loop

    # store 0 in last element
    sd   zero, 0(a4)

    # fence to drain STQ
    fence

    # load base address before rdcycle
    la   a5, dummy

    rdcycle s0

    # pointer chasing chain - 19 safe_ld
    safe_ld a5, 0(a5)
    safe_ld a5, 0(a5)
    safe_ld a5, 0(a5)
    safe_ld a5, 0(a5)
    safe_ld a5, 0(a5)

    safe_ld a5, 0(a5)
    safe_ld a5, 0(a5)
    safe_ld a5, 0(a5)
    safe_ld a5, 0(a5)
    safe_ld a5, 0(a5)

    safe_ld a5, 0(a5)
    safe_ld a5, 0(a5)
    safe_ld a5, 0(a5)
    safe_ld a5, 0(a5)
    safe_ld a5, 0(a5)

    safe_ld a5, 0(a5)
    safe_ld a5, 0(a5)
    safe_ld a5, 0(a5)
    safe_ld a5, 0(a5)

    rdcycle s1
    sub  s0, s1, s0

    la   a0, fmt_cycles
    mv   a1, s0
    call printf

    li   a0, 0
    ld   ra, 8(sp)
    addi sp, sp, 16
    ret
