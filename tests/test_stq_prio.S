.macro safe_ld rd, addr
    .insn i 0x5b, 3, \rd, \addr
.endm

.macro nops n
    .rept \n
    nop
    .endr
.endm

# fail: s11 = block id, a0 = (id << 3) | check
.macro chk reg, expect, id, c
    li   s11, ((\id) << 3) | (\c)
    bne  \reg, \expect, fail
.endm

# A: safe_ld hits the cache, a younger ld forwards from the STQ, a younger ld hits the cache
.macro blkA id, pre, mid
    addi t0, t0, 1
    sd   t0, 0(a0)
    nops \pre
    safe_ld s1, 0(a1)
    nops \mid
    ld   s2, 0(a0)
    ld   s3, 8(a1)
    add  s4, s1, s2
    chk  s1, a3, \id, 1
    chk  s2, t0, \id, 2
    chk  s3, a4, \id, 3
    add  t2, a3, t0
    chk  s4, t2, \id, 4
.endm

# B: safe_ld forwards from the STQ, a younger ld forwards from another STQ entry
.macro blkB id, pre, mid
    addi t0, t0, 1
    addi t1, t0, 1000
    sd   t0, 0(a0)
    sd   t1, 0(a2)
    nops \pre
    safe_ld s1, 0(a0)
    nops \mid
    ld   s2, 0(a2)
    add  s4, s1, s2
    chk  s1, t0, \id, 5
    chk  s2, t1, \id, 6
    add  t2, t0, t1
    chk  s4, t2, \id, 7
.endm

# C: two safe_lds back to back plus a forwarded ld in between
.macro blkC id, pre, mid
    addi t0, t0, 1
    sd   t0, 0(a0)
    nops \pre
    safe_ld s1, 0(a1)
    ld   s2, 0(a0)
    nops \mid
    safe_ld s3, 0(a0)
    chk  s1, a3, \id, 1
    chk  s2, t0, \id, 2
    chk  s3, t0, \id, 3
.endm

.macro sweep blk, base
    \blk (\base+0),  0, 0
    \blk (\base+1),  0, 1
    \blk (\base+2),  0, 2
    \blk (\base+3),  0, 4
    \blk (\base+4),  1, 0
    \blk (\base+5),  1, 1
    \blk (\base+6),  1, 3
    \blk (\base+7),  2, 0
    \blk (\base+8),  2, 2
    \blk (\base+9),  3, 0
    \blk (\base+10), 3, 1
    \blk (\base+11), 4, 0
    \blk (\base+12), 5, 2
    \blk (\base+13), 6, 0
    \blk (\base+14), 8, 1
    \blk (\base+15), 0, 6
.endm

.section .data
.align 6
xarr: .dword 0, 0, 0, 0, 0, 0, 0, 0
.align 6
yarr: .dword 0x1234, 0x5678, 0, 0, 0, 0, 0, 0
.align 6
zarr: .dword 0, 0, 0, 0, 0, 0, 0, 0

.section .text
.globl main
main:
    la   a0, xarr
    la   a1, yarr
    la   a2, zarr
    li   a3, 0x1234
    li   a4, 0x5678
    li   t0, 0
    li   s10, 30
loop:
    sweep blkA, 0
    sweep blkB, 16
    sweep blkC, 32
    addi s10, s10, -1
    bnez s10, loop

    li   a0, 0
    call _exit

fail:
    mv   a0, s11
    call _exit
