#define UNIT_TEST
#include "../host/display.c"
#include <stdio.h>
int main(void){
 video_init();video_vblank(4);assert(view==0xffff);
 active=1;video_vblank(0);
 for(int i=0;i<3;i++){
  active=1;video_vblank(0);assert(received==2080);
  video_vblank(4);assert(!view && releases==i+1);
 }
 for(int skin=0;skin<3;skin++)for(int r=0;r<3;r++){
  int m=skin*4+(r?r+1:0);
  video_init();active=1;video_vblank(m);video_vblank(m);video_vblank(m);
  assert(!active && view==m);
 }
 for(int y=0;y<13;y++)assert(band(y)==(y<3?0:y<10?0x4000:0x6000));
 for(int mode=2;mode<=3;mode++){
  video_init();active=1;video_vblank(mode);video_vblank(mode);video_vblank(mode);
  active=1;video_vblank(mode);video_vblank(mode);
  for(int y=0;y<160;y++)for(int x=0;x<104;x++){
   int t=portrait_tile(mode,x/8,y/8);
   int sx=(t&2047)%20*8+((t&4096)?7-y%8:y%8);
   int sy=(t&2047)/20*8+((t&2048)?7-x%8:x%8);
   assert(sx==(mode==2?y:159-y) && sy==(mode==2?103-x:x));
  }
 }
 puts("PASS portrait tile maps and flips");
 puts("PASS: native page flipping, mode changes, 2 VBlank transfers");
}
