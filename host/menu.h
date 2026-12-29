// Font in VRAM 2600..293F, between the shell and game tiles.
#define DATA WORD(0xc00000)
#define CTRL WORD(0xc00004)
#define CMD (*(volatile u32 *)0xc00004)
static const u8 letters[][5]={
 {126,9,9,9,126},{127,73,73,73,54},{62,65,65,65,34},{127,65,65,34,28},
 {127,73,73,73,65},{127,9,9,9,1},{62,65,73,73,122},{127,8,8,8,127},
 {0,65,127,65,0},{32,64,65,63,1},{127,8,20,34,65},{127,64,64,64,64},
 {127,2,12,2,127},{127,4,8,16,127},{62,65,65,65,62},{127,9,9,9,6},
 {62,65,81,33,94},{127,9,25,41,70},{70,73,73,73,49},{1,1,127,1,1},
 {63,64,64,64,63},{31,32,64,32,31},{127,32,24,32,127},{99,20,8,20,99},
 {3,4,120,4,3},{97,81,73,69,67}
};
static void line(u16 row,u16 x,const char *str,u16 gold){
 CMD=0x40000003UL|((u32)(row*128+x*2)<<16);
 while(*str){
  DATA=*str==' '?0:(gold?0x6000:0x4000)+304+*str-'A';
  str++;
 }
}
extern u16 art[],packed_art[];
static void screen(u16 ofs){
  CTRL=0x8104;CTRL=0x8230;CMD=0x78000003;DATA=0;
  CMD=0x40000003;
  for(u16 i=0;i<28*64;i++)DATA=0;
  CMD=0x66000000;
  for(u16 c=0;c<26;c++)for(u16 y=0;y<8;y++){
   u32 row=0;
   for(u16 x=0;x<5;x++)row=(row<<4)|((letters[c][x]>>y)&1);
   *(volatile u32 *)0xc00000=row<<8;
  }
  CMD=0xc0420000;DATA=0xeee;
  CMD=0xc0000000;DATA=0x222;
  CMD=0xc0600000;
  for(u16 i=0;i<16;i++)DATA=art[5792+i];
  CMD=0x70000000;
  for(u16 i=5908;i<packed_art[0]/2;i++)DATA=art[i];
  const u8 *cells=(const u8 *)(art+5808);
  for(u16 y=0;y<10;y++){
   CMD=0x40140003UL|((u32)(y+ofs)<<23);
   for(u16 x=0;x<20;x++)DATA=0x6180+*cells++;
  }
}
static void show_menu(const Controls *s,u16 first){
 if(first){
  screen(1);
  if(s->warnings&VERSION_WARN)line(20,2,"VERSION",1);
  if(s->warnings&PAD_WARN)line(20,11,"PADDED",1);
  if(s->warnings&AUDIN_WARN)line(20,19,"NO AUDIN",1);
  if(s->warnings&EEPROM_WARN)line(20,29,"NO EEPROM",1);
  line(22,9,"LEFT OR RIGHT TO CHANGE",0);
  line(24,12,"START TO RESUME",0);
 }
 line(12,5,"BEZEL",s->row==0);
 line(12,22,s->bezel==2?"OFF       ":s->bezel?"MIDNIGHT  ":"CLASSIC   ",s->row==0);
 line(14,5,"ORIENTATION",s->row==1);
 line(14,22,s->choice==AUTO?"AUTO         ":s->choice==CLOCKWISE?"CLOCKWISE    ":s->choice==ANTICLOCKWISE?"ANTICLOCKWISE":"NONE         ",s->row==1);
 line(16,5,"CPU GPU TURBO",s->row==2);
 line(16,22,s->turbo?"ON ":"OFF",s->row==2);
 line(18,5,"SAVE SETTINGS",s->row==3);
 line(18,22,s->save==2?"SAVED  ":s->save==3?"FAILED ":"PRESS B",s->row==3);
 CTRL=0x8144;
}
