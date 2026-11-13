.macro safe_ld rd, addr
    .insn i 0x5b, 3, \rd, \addr
.endm

.section .rodata
fmt_cycles:
    .string "cycles: %lu\n"

.section .data
.align 3
array:
    .fill 21, 8, 0

.section .text
.globl main

main:
    addi sp, sp, -16
    sd   ra, 8(sp)

    fence

    la   a4, array
    li   a5, 0

    rdcycle s0

    # step 1
    li   t0, 1
    slli t1, a5, 3
    add  t1, t1, a4
    sd   t0, 0(t1)
    safe_ld a5, 0(t1)

    # step 2
    li   t0, 2
    slli t1, a5, 3
    add  t1, t1, a4
    sd   t0, 0(t1)
    safe_ld a5, 0(t1)

    # step 3
    li   t0, 3
    slli t1, a5, 3
    add  t1, t1, a4
    sd   t0, 0(t1)
    safe_ld a5, 0(t1)

    # step 4
    li   t0, 1
    slli t1, a5, 3
    add  t1, t1, a4
    sd   t0, 0(t1)
    safe_ld a5, 0(t1)

    # step 5
    li   t0, 2
    slli t1, a5, 3
    add  t1, t1, a4
    sd   t0, 0(t1)
    safe_ld a5, 0(t1)

    # step 6
    li   t0, 1
    slli t1, a5, 3
    add  t1, t1, a4
    sd   t0, 0(t1)
    safe_ld a5, 0(t1)

    # step 7
    li   t0, 2
    slli t1, a5, 3
    add  t1, t1, a4
    sd   t0, 0(t1)
    safe_ld a5, 0(t1)

    # step 8
    li   t0, 3
    slli t1, a5, 3
    add  t1, t1, a4
    sd   t0, 0(t1)
    safe_ld a5, 0(t1)

    # step 9
    li   t0, 1
    slli t1, a5, 3
    add  t1, t1, a4
    sd   t0, 0(t1)
    safe_ld a5, 0(t1)

    # step 10
    li   t0, 2
    slli t1, a5, 3
    add  t1, t1, a4
    sd   t0, 0(t1)
    safe_ld a5, 0(t1)

    rdcycle s1
    sub  s0, s1, s0

    la   a0, fmt_cycles
    mv   a1, s0
    call printf

    li   a0, 0
    ld   ra, 8(sp)
    addi sp, sp, 16
    ret
