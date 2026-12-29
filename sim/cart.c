#include <stdio.h>
#include <stdint.h>
#include <assert.h>
#include <string.h>
typedef uint32_t u32;
typedef uint16_t u16;
typedef uint8_t u8;
#include "../host/cart.h"
#include "../host/cart_sizes.h"
#define SIX 4096
#define KEY_X 1024
#define KEY_Y 512
#define KEY_Z 256
#include "../host/controls.h"
static u8 image[524352];
static u32 crc32(const u8 *p,u32 n){
 u32 v=~0u;
 while(n--){v^=*p++;for(int j=0;j<8;j++)v=(v>>1)^((v&1)?0xedb88320:0);}
 return ~v;
}
static Cart load(const char *file,u8 *p,u32 len){
 Cart c;
 assert(suffix((const u8*)file,strlen(file)));
 assert(!parse_cart(&c,p,len));
 identify_cart(&c,crc32(p+c.offset,c.bytes));
 return c;
}
int main(void){
 for(int n=1;n<=5;n++)assert(eeprom_kind(n)==n && eeprom_kind(n|128)==(n|8));
 assert(!eeprom_kind(0)&&!eeprom_kind(6)&&!eeprom_kind(0x41)&&!eeprom_kind(0xff));
 assert(cart_match(131072,0x7f0ec7ad));
 assert(cart_match(262144,0x139f301d));
 assert(cart_match(524288,0x2393135f));
 assert(cart_match(262080,0x6eb659d7));
 assert(!cart_match(262144,0x6eb659d7));
 assert(!cart_match(131072,0x139f301d));
 assert(!cart_match(524288,0));
 puts("PASS direct size lookup and unknown CRC rejection");
 Cart a,b;
 assert(crc32((const u8*)"123456789",9)==0xcbf43926);
 memcpy(image,"LYNX",4);image[8]=1;
 memcpy(image+10,"Test",4);memcpy(image+42,"Maker",5);
 for(u32 i=64;i<sizeof image;i++)image[i]=(i*73)^(i>>8);
 for(u32 size=131072;size<=524288;size*=2){
  image[5]=size>>16;
  a=load("raw.LnX",image+64,size);b=load("header.lYx",image,size+64);
  assert(!a.offset && b.offset==64 && a.bytes==size && b.bytes==size);
  assert(a.page0==size/256 && b.page0==a.page0 && !a.page1 && !b.page1);
  assert(a.automatic==b.automatic && a.crc==b.crc);
  assert(!strcmp((char*)b.title,"Test") && !strcmp((char*)b.maker,"Maker"));
  assert(parse_cart(&b,image,size+63));
 }
 assert(!suffix((u8*)"x.bin",5));
 assert(parse_cart(&a,image,0)&&parse_cart(&a,image,2)&&parse_cart(&a,image,63));
 assert(parse_cart(&a,image,64)&&parse_cart(&a,image,524353)&&parse_cart(&a,image+64,524289));
 assert(parse_cart(&a,image+64,8));
 a=load("odd.lyx",image+64,131073);
 assert(a.page0==1024 && a.padded==262144 && (a.warnings&PAD_WARN));
 image[5]=2;image[7]=1;image[8]=2;image[58]=2;image[59]=3;image[60]=1;image[63]=42;
 b=load("dual.LYX",image,196608+64);
 assert(b.page0==512 && b.page1==256 && b.audin==0 && b.spare[2]==42);
 assert(b.automatic==ANTICLOCKWISE && b.warnings==(VERSION_WARN|AUDIN_WARN));
 b=load("two.lnx",image,393216+64);
 assert(b.audin && !(b.warnings&AUDIN_WARN) && b.page1==256);
 assert(parse_cart(&b,image,393216+63));
 image[5]=4;image[7]=0;image[8]=1;
 b=load("alpine.lyx",image,524288+64);
 assert(b.audin && b.eeprom==1 && !b.warnings && b.page0==1024);
 image[59]=0;assert(parse_cart(&b,image,524288+64));
 assert(cart_match(524288,0x6be0e860)&&cart_match(524288,0x95a1ea09));
 puts("PASS AUDIN sizes, partial image guard and paired sets");
 puts("PASS mixed extensions, CRC, fields, sizes, padding and malformed input");
 image[5]=2;image[7]=1;image[59]=3;
 b=load("dual.LYX",image,196608+64);
 const u32 keys[]={0x7f0ec7ad,0xdcd723e3,0xac564baa,0xa53649f1,0x4d5d94f4,
  0x97501709,0x0271b6e9,0x006fd398,0xbcd10c3a,0x689f31a4,0x95a1ea09,0x6be0e860,0xbb27e6f0};
 for(int i=0;i<13;i++){
  a=load("game.lnx",image+64,i==10||i==11?524288:131072);
  identify_cart(&a,keys[i]);
  assert(a.automatic==(i<5?CLOCKWISE:i<10?ANTICLOCKWISE:0));
  if(i>=10)assert(a.page0==1024 && a.padded==(i==12?262144:524288) && a.audin==(i!=12) && a.eeprom==(i!=12));
  if(i<10){
   b.rotation=i<5?2:1;identify_cart(&b,keys[i]);
   assert(b.automatic==a.automatic);
  }
 }
 identify_cart(&b,0x95a1ea09);assert(b.page0==512);
 b.rotation=7;identify_cart(&b,0);assert(!b.automatic);
 Controls s={0};
 core_options(&s,0x3231);restore(&s,0xffff,CLOCKWISE);
 assert(s.bezel==2 && s.turbo==1 && s.orientation==CLOCKWISE);
 restore(&s,0xa5f0,CLOCKWISE);assert(!s.bezel && !s.turbo);
 core_options(&s,0x3030);assert(!s.bezel && !s.turbo);
 puts("PASS core defaults and per-game override");
 restore(&s,0xa5f0,CLOCKWISE);assert(s.orientation==CLOCKWISE && s.choice==AUTO);
 restore(&s,0xa5d2,ANTICLOCKWISE);assert(s.orientation==CLOCKWISE);
 restore(&s,0xa596,CLOCKWISE);assert(s.orientation==0 && s.choice==FORCE_NONE);
 restore(&s,0xffff,ANTICLOCKWISE);assert(s.orientation==ANTICLOCKWISE);
 restore(&s,0xffff,0);assert(!s.orientation);
 const u16 dirs[3][4]={{1,2,4,8},{4,8,2,1},{8,4,1,2}};
 for(int r=0;r<3;r++){
  restore(&s,0xffff,r);
  for(int i=0;i<4;i++)assert(controls(&s,SIX|KEY_X|KEY_Y|128|48|(1<<i))==(496|dirs[r][i]));
 }
 puts("PASS 13 database entries, priorities, migration, reload, D-pad and buttons");
}
