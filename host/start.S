/* SPDX-License-Identifier: GPL-3.0-or-later
 * RAM startup adapted from EverBoy se_boot.inc. */
.section .vectors,"ax"
.global start
.long 0xfffffc,start
.rept 62
.long trap
.endr
.ascii "SEGA MEGA DRIVE "
.ascii "(C)PEZZ 2026.DEC"
.ascii "EVERLYNX"
.org 0x150,32
.ascii "EVERLYNX"
.org 0x180,32
.ascii "GM 00000000-00"
.word 0
.ascii "J               "
.long 0,0x3fff,0xff0000,0xffffff
.org 0x1e8,32
.global core_defaults
core_defaults: .ascii "00"
.org 0x1f0,32
.ascii "JUE             "
start:
 move.w #0x2700,%sr
 move.b 0xa10001,%d0
 andi.b #15,%d0
 beq.s ready
 move.l #0x53454741,0xa14000
ready:
 lea __source,%a0
 lea ram_start,%a1
 move.w #__last_word,%d0
5: move.w (%a0)+,(%a1)+
 dbra %d0,5b
 jmp ram_start
trap:
 move.w #0x2700,%sr
 move.w 0xc00004,%d0
 move.w #0x8104,0xc00004
 move.w #0x8700,0xc00004
 move.l #0xc0000000,0xc00004
 move.w #0x0e0e,0xc00000
6: bra.s 6b
.section .text.start,"ax"
ram_start:
 move.l #0xfffffc,%sp
 lea 0xc00000,%a5
 lea 4(%a5),%a6
7: move.w (%a6),%d0
 btst #1,%d0
 bne.s 7b
 move.w #0x8104,(%a6)
8: move.w (%a6),%d0
 btst #9,%d0
 beq.s 8b
 /* Set mode 5 with DMA off and initialise only display registers.
    Do not touch the DMA command registers during startup. */
 lea regs(%pc),%a0
 moveq #18,%d0
1: move.w (%a0)+,(%a6)
 dbra %d0,1b
 move.l #0xc0000000,(%a6)
 move.w #0x0eee,(%a5)
 lea ram_start(%pc),%a0
 move.w #__last_word,%d0
 moveq #0,%d1
9: add.w (%a0)+,%d1
 dbra %d0,9b
 tst.w %d1
 beq.s copy_ok
 move.l #0xc0000000,(%a6)
 move.w #0xe,(%a5)
bad: bra.s bad
copy_ok:
 move.l #0xc0000000,(%a6)
 move.w #0x00ee,(%a5)
 moveq #0,%d1
 move.l #0x40000010,(%a6)
 moveq #19,%d0
3: move.l %d1,(%a5)
 dbra %d0,3b
 move.l #0x40000000,(%a6)
 move.w #16383,%d0
2: move.l %d1,(%a5)
 dbra %d0,2b
 move.l #0xc0000000,(%a6)
 move.w #0x00e0,(%a5)
 jsr launch
halt: bra.s halt
regs:
 .word 0x8004,0x8104,0x8230,0x8300,0x8407,0x8578,0x8600,0x8700
 .word 0x8800,0x8900,0x8a00,0x8b00,0x8c81,0x8d3e,0x8e00,0x8f02
 .word 0x9001,0x9100,0x9200
.section .note.GNU-stack,"",@progbits
