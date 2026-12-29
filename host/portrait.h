// Build before the core starts or while paused. The two views share all 384 patterns.
// A 23 x 28 shell minus the 13 x 20 live window exactly fills 0..383.
static u16 portrait[6144];
void prepare_shell(u16 rotation,u16 skin){
 if(!rotation || skin==2 || prepared)return;
 prepared=1;
 u16 *out=portrait;
 for(u16 ty=0;ty<224;ty+=8)for(u16 tx=0;tx<184;tx+=8){
  if(ty>=32 && ty<192 && tx>=40 && tx<144)continue;
  for(u16 row=ty;row<ty+8;row++){
   u16 x=row+48;
   if(row<4 || row>=220){
    for(u16 i=0;i<2;i++)*out++=0;
    continue;
   }
   if(row<29)x=2*(row-4)+2;
   else if(row>=195)x=2*(row-195)+269;
   u16 word=0;
   for(u16 i=0;i<8;i++){
    int y=199-tx-i;
    // Compact the two grips without squashing the cross or the buttons.
    if(row<29){
     if(y>=95 && y<=121)y=108+2*(y-108);
     else if(y>=82 && y<=134)y=y<108?81:135;
    }else if(row>=195){
     if(y>=52 && y<=67)y=58+2*(y-60);
     else if(y>=148 && y<=163)y=160+2*(y-156);
     else if(y>=40 && y<52)y=34;
     else if(y>=164 && y<=176)y=182;
     else if(y>=68 && y<148)y=73+(((y-68)*7)>>3);
    }
    if(y>=184)y+=((y-184)>>1);
    u16 tile=shell_map[(y>>3)*40+(x>>3)];
    u16 pair=shell_tiles[tile*16+(y&7)*2+((x>>2)&1)];
    word=(word<<4)|((pair>>(12-4*(x&3)))&15);
    if((i&3)==3)*out++=word;
   }
  }
 }
 for(u16 i=0;i<16;i++)portrait[i]=0;
}
