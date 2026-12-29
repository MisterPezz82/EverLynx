#pragma once
// Display values match the existing tile and joypad transforms.
// Choice 3 was invalid in the original settings and now means forced None.
enum {AUTO=0,CLOCKWISE=1,ANTICLOCKWISE=2,FORCE_NONE=3};
enum {VERSION_WARN=1,PAD_WARN=2,AUDIN_WARN=4,EEPROM_WARN=8,EEPROM_93C46=1};
typedef struct {u32 crc;u16 rotation,page,audin,eeprom;} Game;
#include "game_db.h"
typedef struct {
 u32 bytes,offset,padded,crc;
 u16 page0,page1,version,warnings,automatic;
 u8 title[33],maker[17],rotation,audin,eeprom,spare[3];
} Cart;
static inline u16 resolve_rotation(u16 choice,u16 automatic){
 return choice==FORCE_NONE?0:choice?choice:automatic;
}
static inline u16 little16(const volatile u8 *p){return p[0]|((u16)p[1]<<8);}
static inline int page_ok(u16 p){return p==256||p==512||p==1024||p==2048;}
static inline int suffix(const u8 *s,u16 n){
 if(n<4)return 0;
 s+=n-4;
 return s[0]=='.' && (s[1]|32)=='l' && ((s[2]|32)=='n'||(s[2]|32)=='y') && (s[3]|32)=='x';
}
static inline const char *parse_cart(Cart *c,const volatile u8 *p,u32 len){
 for(u16 i=0;i<sizeof *c;i++)((u8*)c)[i]=0;
 if(!len)return "EMPTY ROM";
 if(len<4)return "TRUNCATED ROM";
 if(p[0]=='L' && p[1]=='Y' && p[2]=='N' && p[3]=='X'){
  if(len<64)return "SHORT HEADER";
  c->offset=64;
  c->page0=little16(p+4);c->page1=little16(p+6);c->version=little16(p+8);
  for(u16 i=0;i<32;i++)c->title[i]=p[10+i];
  for(u16 i=0;i<16;i++)c->maker[i]=p[42+i];
  c->rotation=p[58];c->audin=p[59]&1;c->eeprom=p[60];
  for(u16 i=0;i<3;i++)c->spare[i]=p[61+i];
  if(c->version!=1)c->warnings|=VERSION_WARN;
  if(!page_ok(c->page0)||(c->page1&&!page_ok(c->page1)))return "INVALID BANK";
 }
 c->bytes=len-c->offset;
 if(c->bytes<256)return "TRUNCATED ROM";
 if(c->bytes>524288)return "ROM TOO LARGE";
 if(c->offset){
  u32 declared=((u32)c->page0+c->page1)<<8;
  if(declared>524288)return "BANKS TOO LARGE";
  if(c->bytes<declared)return "TRUNCATED ROM";
  if(c->bytes>declared && !(c->audin && c->bytes==2*declared))return "BANK SIZE ERROR";
 }else{
  c->page0=256;
  while(((u32)c->page0<<8)<c->bytes)c->page0<<=1;
 }
 return 0;
}
static inline u16 eeprom_kind(u8 flags){
 u16 chip=flags&7;
 return !(flags&0x78) && chip>=1 && chip<=5 ? chip|((flags&128)>>4) : 0;
}
static inline void identify_cart(Cart *c,u32 crc){
 c->crc=crc;c->automatic=c->rotation<=2?c->rotation:0;
 for(u16 i=0;i<sizeof games/sizeof *games;i++){
  const Game *g=games+i;
  if(g->crc!=crc)continue;
  if(g->rotation)c->automatic=g->rotation;
  if(!c->offset && g->page){
   c->page0=g->page;c->audin=g->audin;c->eeprom=g->eeprom;
  }
  break;
 }
 c->padded=((u32)c->page0+c->page1)<<8;
 if(c->padded<c->bytes)c->padded=c->bytes;
 if(c->bytes<c->padded)c->warnings|=PAD_WARN;
 // Only expose the upper half if the payload contains BOTH complete sets.
 if(c->audin && c->bytes!=((u32)(c->page0+c->page1)<<9)){
  c->warnings|=AUDIN_WARN;c->audin=0;
 }
 if(c->eeprom && !eeprom_kind(c->eeprom))c->warnings|=EEPROM_WARN;
}
