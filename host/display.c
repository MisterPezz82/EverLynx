// Mega Drive side of the EverLynx video port. Call once at VBlank entry.
// Requires 40 cells, 64-wide plane A at C000, blank B, auto-increment 2.
// Reserve CRAM bank 1 for the shell. Lynx source bands use banks 0, 2 and 3.
typedef unsigned short u16;
typedef unsigned long u32;
static inline u16 portrait_tile(u16 mode,u16 x,u16 y){
 // Transposed source with horizontal or vertical VDP flip.
 return mode==2 ? 0x800+20*(12-x)+y : 0x1000+20*x+19-y;
}
static inline u16 band(u16 row){return row<3?0:row<10?0x4000:0x6000;}
#ifdef UNIT_TEST
#include "fake_vdp.h"
#else
#define REG(a) (*(volatile u16 *)(a))
#define CTRL REG(0xc00004)
#define DATA REG(0xc00000)
#define CMD (*(volatile u32 *)0xc00004)
extern const u16 packed_art[];
u16 art[12288];
#define shell_tiles art
#define shell_end (art+4656)
#define shell_map (art+4656)
#define shell_cram (art+5776)
#include "unpack.h"
static u16 prepared;
void load_art(void){prepared=0;unpack((unsigned char*)art,(const unsigned char*)packed_art);}
extern void vdp_dma_command(u32 command);
static void dma(u32 src,u16 dest,u16 words){
 src>>=1;
 CTRL=0x9300|(words&255);CTRL=0x9400|(words>>8);
 CTRL=0x9500|(src&255);CTRL=0x9600|((src>>8)&255);CTRL=0x9700|((src>>16)&127);
 vdp_dma_command(0x40000080UL|((u32)(dest&0x3fff)<<16)|(dest>>14));
 while(CTRL&2){}
}
#include "portrait.h"
static void layout(u16 mode,u16 bank){
 u16 rot=mode&3,skin=mode>>2;
 static const u16 dark[16]={0,0,0x200,0x222,0x422,0x422,0x422,0x644,0x866,0xeee,0x02e,0x08e,0x0ce,0x68e,0xae0,0xee0};
 CTRL=0x8114;
 if(!bank && skin!=2){

  CMD=0x40000000;
  const u16 *p=rot?portrait:shell_tiles;
  const u16 *end=rot?portrait+6144:shell_end;
  while(p<end)DATA=*p++;
 }
 u16 index=0;
 CMD=0xc0200000;
 for(u16 i=0;i<16;i++)DATA=skin==1?dark[i]:shell_cram[i];
 CMD=0x78000003;DATA=rot?4:0;
 CMD=bank?0x60000002UL:0x40000003UL;
 for(u16 y=0;y<28;y++){
  for(u16 x=0;x<40;x++){
   u16 t=0,base=bank?768:384;
   if(rot){
    if(x>=13 && x<26 && y>=4 && y<24){
     u16 col=x-13;
     t=band(rot==2?12-col:col)|(base+portrait_tile(rot,col,y-4));
    }else if(skin!=2 && x>=8 && x<31){
     t=rot==2?0x2000+index:0x3800+383-index;
     index++;
    }
   }else if(x>=10 && x<30 && y>=7 && y<20)t=band(y-7)|(base+(y-7)*20+x-10);
   else if(skin!=2)t=0x2000|shell_map[y*40+x];
   DATA=t;
  }
  for(u16 x=40;x<64;x++)DATA=0;
 }
}
static void complete(u16 bank){
 CTRL=bank?0x8228:0x8230;
 CMD=0xc0000000;
 for(u16 i=0;i<16;i++)DATA=REG(0x320000+2*i);
 CMD=0xc0400000;
 for(u16 i=0;i<32;i++)DATA=REG(0x320080+2*i);
 REG(0x320020)=1;
 CTRL=0x8154;
}
static u16 available(void){return REG(0x320020)&1;}
#endif
static u16 view,position,bank;
void video_init(void){
 view=0xffff;position=0;bank=0;
}
void video_vblank(u16 requested){
 if(!available())return;
 if(!position && view!=requested){
  view=requested;bank=0;layout(view,0);
  layout(view,1);
  return;
 }
 dma(0x300000UL+2*position,(bank?0x6000:0x3000)+2*position,2080);
 position+=2080;
 if(position==4160){complete(bank);position=0;bank^=1;}
}
