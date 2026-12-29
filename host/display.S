.text
.global vdp_dma_command,packed_art
vdp_dma_command:
 move.w 4(%sp),0xc00004
 move.w 6(%sp),0xc00004
 nop
 rts
.balign 2
packed_art: .incbin "build/packed.bin"
.section .note.GNU-stack,"",@progbits
