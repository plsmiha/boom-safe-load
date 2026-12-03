.macro safe_ld rd, addr
    .insn i 0x5b, 3, \rd, \addr
.endm

.macro nops n
    .rept \n
    nop
    .endr
.endm

# gap_stq_safeld = nops between the store and the safe_ld
# gap_safeld_ld = nops between the safe_ld and the normal ld
.macro block gap_stq_safeld, gap_safeld_ld
    fence
    addi t0, t0, 1             # new value for every block: 1, 2, 3, ...
    sd   t0, 0(a0)             # store into stq_val
    nops \gap_stq_safeld
    safe_ld s1, 0(a1)          # safeld_val (0x5afe): cache hit, held until oldest
    nops \gap_safeld_ld
    ld   s2, 0(a0)             # stq_val: normal ld, takes t0 from the store
.endm

.section .data
.align 6                       # own cache line
stq_val:    .dword 0          # written by the store, read back by the normal ld
.align 6                       # own cache line
safeld_val: .dword 0x5afe     # read by the safe_ld

.section .text
.globl main
main:
    la   a0, stq_val
    la   a1, safeld_val
    li   t0, 0
    ld   t1, 0(a1)             # bring safeld_val into the cache

    # 16 blocks = combinations
    .irp gs, 0, 1
    .irp gl, 5, 6, 7, 8, 9, 10, 11, 12
    block \gs, \gl
    .endr
    .endr

    fence
    li   a0, 0                 
    call _exit                 
