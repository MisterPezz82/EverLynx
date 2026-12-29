typedef unsigned short u16;
typedef unsigned long u32;
typedef unsigned char u8;
#define WORD(a) (*(volatile u16 *)(a))
#define IO(n) WORD(0x320000UL+(n))
#define PAD (*(volatile u8 *)0xa10003)
extern void prepare_shell(u16,u16);
extern void load_art(void),video_init(void),video_vblank(u16 large);
static inline u16 sample(u16 th){
 PAD=th;
 __asm__ volatile("nop; nop; nop; nop" ::: "memory");
 return PAD;
}
#include "pad.h"
#include "cart.h"
#include "metadata.h"
#include "controls.h"
#include "menu.h"
static void status(const char *msg){
 u16 len=0;while(msg[len])len++;
 while(len && msg[len-1]==' ')len--;
 line(17,11,"                  ",0);
 line(17,20-len/2,msg,0);
 CTRL=0x8144;
}
#include "cart_sizes.h"
// The EDAPP window is mapped independently of the file length. Only
// enable the core after a known payload match or an exact length query.
static u32 uploaded_crc(void){
 u32 high=IO(0x64);
 return (high<<16)|IO(0x66);
}
void launch(void){
 const volatile u16 *game=(const volatile u16 *)0x4000;
 const volatile u8 *boot=(const volatile u8 *)0x3e00;
 *(volatile u8 *)0xa10009=64;
 load_art();
 CMD=0xc0000000;DATA=0x0ee0;
 screen(4);

 u16 id=0;
 for(u16 attempt=0;attempt<4096;attempt++){
  id=IO(0x40);
  if(id==0x4c58)break;
 }
 if(id!=0x4c58){status("MAPPER ERROR");return;}
 IO(0x40)=0;
 Cart cart;
 const volatile u8 *image=(const volatile u8*)game;
 u32 offset=game[0]==0x4c59 && game[1]==0x4e58?64:0;
 u32 declared=offset?((u32)little16(image+4)+little16(image+6))<<8:0;
 game+=offset>>1;
 status(offset?"HEADER LOAD":"DIRECT LOAD");
 IO(0x48)=0;
 for(u16 i=0;i<512;i++)IO(0x4a)=boot[i];
 u32 pos=0,crc=0,len=0;
 // Probe normal boundaries once, never beyond the mapped 512 KiB payload.
 // A declared header constrains the match (including longer overdumps).
 IO(0x44)=0;IO(0x46)=8;IO(0x48)=0;
 CMD=0x49980003;
 for(u16 i=0;i<16;i++)DATA=0x6181;
 for(u16 chunk=1;chunk<=16;chunk++){
  u32 end=(u32)chunk<<14;
  if(chunk==8 && !offset){
   // Two raw releases are exactly 64 bytes short of a full bank.
   while(pos<131040UL)IO(0x4e)=game[pos++];
   crc=uploaded_crc();
   if(cart_match(262080,crc)){len=262080;break;}
  }
  while(pos<end)IO(0x4e)=game[pos++];
  CMD=0x49960003UL+((u32)chunk<<17);
  DATA=0x6182;
  if(chunk&3)continue;
  u32 bytes=pos<<1;
  if(offset && bytes!=declared && !((image[59]&1)&&bytes==2*declared))continue;
  crc=uploaded_crc();
  if(cart_match(bytes,crc)){len=offset+bytes;break;}
 }
 if(!len){

  const char *error=file_length(&len);
  if(error){status(error);return;}
  pos=0;
 }
 const char *error=parse_cart(&cart,image,len);
 if(error){status(error);return;}
 if(!pos){
  // Unknown image. Repeat with exact size so odd-byte CRC and padding
  // behave exactly like the original metadata loader.
  IO(0x44)=cart.bytes;IO(0x46)=cart.bytes>>16;IO(0x48)=0;
  while(pos<(cart.bytes>>1))IO(0x4e)=game[pos++];
  if(cart.bytes&1){IO(0x4e)=((u16)image[len-1]<<8)|255;pos++;}
  crc=uploaded_crc();
 }
 identify_cart(&cart,crc);
 IO(0x54)=eeprom_kind(cart.eeprom);
 while(pos<(cart.padded>>1)){IO(0x4e)=0xffff;pos++;}
 // Both file formats use payload address zero and identical bank setup.
 IO(0x44)=cart.page0<<8;IO(0x46)=cart.page0>>8;
 IO(0x48)=0;
 // The first synthetic header word selects AUDIN on the stripped payload.
 IO(0x4c)=cart.audin;IO(0x4c)=1;IO(0x4c)=cart.page0>>8;IO(0x4c)=cart.page1>>8;
 status("WAITING FOR CORE");
 extern const u16 core_defaults;
 Controls state={0};
 core_options(&state,core_defaults);
 u16 stage=0;
 state.warnings=cart.warnings;
 restore(&state,IO(0x50),cart.automatic);
 prepare_shell(state.orientation,state.bezel);
 IO(0x40)=run_flags(&state);
 for(;;){
  // The status blank bit can stay set while the display is off.
  while((WORD(0xc00008)>>8)!=128){}
  while((WORD(0xc00008)>>8)!=224){}
  u16 was_menu=state.menu,old=state.prev;
  IO(0x42)=controls(&state,buttons());
  if(state.menu){
   if(!was_menu)IO(0x40)=run_flags(&state)|2;
   if(state.save==1){
    u16 value=setting_word(&state);
    IO(0x50)=value;
    state.save=IO(0x50)==value?2:3;
   }
   if(!was_menu || old!=state.prev)show_menu(&state,!was_menu);
  }else{
   if(was_menu){screen(4);status("WAITING FOR CORE");prepare_shell(state.orientation,state.bezel);IO(0x40)=run_flags(&state);stage=0;}
   if(stage!=16){
    u16 p=IO(0x52)&15;
    if(IO(0x20)&1){
     // A blank BIOS frame should not hide the boot status.
     if(!(IO(2)|IO(0x82)|IO(0xa2))){IO(0x20)=1;status("WAITING FOR GAME");continue;}
     video_init();stage=16;
    }
    else if(p!=stage){
     stage=p;
     status(p&4?"CARTRIDGE READ  ":p&2?"RAM ACTIVE      ":"CORE STARTED    ");
    }
   }
   if(stage==16)video_vblank((state.orientation?1+state.orientation:0)|(state.bezel<<2));
  }
 }
}
