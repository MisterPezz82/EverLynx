ENTRY(start)
SECTIONS {
 .vectors 0 : { *(.vectors) }
 ASSERT(SIZEOF(.vectors)<=0x400,"Copy stub too large")
 .text 0xff0000 : AT(0x400) {
  *(.text.start) *(.text*) *(.rodata*)
  . = ALIGN(2);
  SHORT(0)
 }
 __source = LOADADDR(.text);
 __last_word = SIZEOF(.text)/2 - 1;
 ASSERT(__source+SIZEOF(.text)<=0x3e00,"Launcher overlaps private BIOS")
 .data : { *(.data*) }
 ASSERT(SIZEOF(.data)==0,"No initialised RAM")
 .bss (NOLOAD) : { *(.bss*) *(COMMON) }
 ASSERT(. < 0xffe000,"Work RAM overlaps stack")
 /DISCARD/ : { *(.comment) *(.note*) }
}
