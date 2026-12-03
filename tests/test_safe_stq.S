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

    la   a4, array

    # bring array's cache lines into the D-cache before rdcycle s0
    # (array[0], array[8], array[9] cover every line array[0..9] can touch)
    sd   zero, 0(a4)
    sd   zero, 64(a4)
    sd   zero, 72(a4)
    fence

    li   a5, 0

    rdcycle s0

    # step 1: store 1 into array[0], load it back -> a5 = 1
    li   t0, 1
    slli t1, a5, 3
    add  t1, t1, a4
    sd   t0, 0(t1)
    safe_ld a5, 0(t1)

    # step 2: store 2 into array[1], load it back -> a5 = 2
    li   t0, 2
    slli t1, a5, 3
    add  t1, t1, a4
    sd   t0, 0(t1)
    safe_ld a5, 0(t1)

    # step 3: store 3 into array[2], load it back -> a5 = 3
    li   t0, 3
    slli t1, a5, 3
    add  t1, t1, a4
    sd   t0, 0(t1)
    safe_ld a5, 0(t1)

    # step 4: store 4 into array[3], load it back -> a5 = 4
    li   t0, 4
    slli t1, a5, 3
    add  t1, t1, a4
    sd   t0, 0(t1)
    safe_ld a5, 0(t1)

    # step 5: store 5 into array[4], load it back -> a5 = 5
    li   t0, 5
    slli t1, a5, 3
    add  t1, t1, a4
    sd   t0, 0(t1)
    safe_ld a5, 0(t1)

    # step 6: store 6 into array[5], load it back -> a5 = 6
    li   t0, 6
    slli t1, a5, 3
    add  t1, t1, a4
    sd   t0, 0(t1)
    safe_ld a5, 0(t1)

    # step 7: store 7 into array[6], load it back -> a5 = 7
    li   t0, 7
    slli t1, a5, 3
    add  t1, t1, a4
    sd   t0, 0(t1)
    safe_ld a5, 0(t1)

    # step 8: store 8 into array[7], load it back -> a5 = 8
    li   t0, 8
    slli t1, a5, 3
    add  t1, t1, a4
    sd   t0, 0(t1)
    safe_ld a5, 0(t1)

    # step 9: store 9 into array[8], load it back -> a5 = 9
    li   t0, 9
    slli t1, a5, 3
    add  t1, t1, a4
    sd   t0, 0(t1)
    safe_ld a5, 0(t1)

    # step 10: store 10 into array[9], load it back -> a5 = 10
    li   t0, 10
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
    call _exit                 # exit directly (returning from main crashes at exit)
