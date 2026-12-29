#include <assert.h>
#include <stdio.h>
typedef unsigned short u16;
static u16 phase,values[9]={63,51,63,51,63,48,63,63,63};
static u16 sample(u16 th){
 assert(phase<9 && th==((phase&1)?0:64));
 return values[phase++];
}
#include "../host/pad.h"
typedef unsigned int u32;typedef unsigned char u8;
#include "../host/cart.h"
#include "../host/controls.h"
int main(void){
 Controls s={0};
 for(int i=0;i<90;i++)assert(controls(&s,65)==1 && !s.menu && !s.bezel);
 assert(controls(&s,68)==64 && controls(&s,72)==128);
 assert(controls(&s,128)==256 && controls(&s,48)==48);
 for(int i=0;i<44;i++){controls(&s,64);assert(!s.menu);}
 controls(&s,64);assert(s.menu);
 controls(&s,72);assert(!s.bezel);
 controls(&s,0);controls(&s,8);controls(&s,8);assert(s.bezel);
 controls(&s,0);assert(!controls(&s,128) && !s.menu);
 assert(!controls(&s,128));controls(&s,0);assert(controls(&s,128)==256);
 assert(buttons()==SIX);
 phase=0;values[6]=59;assert(controls(&s,buttons())==64);
 phase=0;values[6]=61;assert(controls(&s,buttons())==128);
 assert(controls(&s,SIX|KEY_X|KEY_Y|48|1)==241);
 for(int i=0;i<60;i++)assert(!controls(&s,SIX|64) && !s.menu);
 phase=0;values[6]=62;assert(!controls(&s,buttons()) && s.menu && s.bezel);
 controls(&s,SIX);controls(&s,SIX|4);assert(!s.bezel);
 controls(&s,SIX|128);assert(!s.menu);
 controls(&s,SIX);assert(controls(&s,SIX|128)==256);
 phase=0;values[7]=51;assert(buttons()==0);
 phase=0;values[5]=51;values[0]=46;assert(buttons()==17);
 for(int i=0;i<24;i++){
  Controls a={.bezel=i%3,.choice=(i/3)%4,.turbo=i/12},b={0};
  a.orientation=resolve_rotation(a.choice,0);restore(&b,setting_word(&a),0);
  assert(b.bezel==a.bezel && b.orientation==a.orientation && b.turbo==a.turbo);
  assert(run_flags(&b)==(1+4*a.turbo+8*(a.orientation!=0)));
  assert(controls(&b,1)==(a.orientation==1?4:a.orientation==2?8:1));
 }
 Controls m={.menu=1};
 restore(&m,0xffff,0);restore(&m,0xa511,0);assert(!m.bezel);
 for(int i=1;i<4;i++){
  controls(&m,2);controls(&m,0);assert(m.row==i);
  controls(&m,i==3?16:8);controls(&m,0);
 }
 assert(m.choice==FORCE_NONE && m.turbo && m.save && m.menu);
 puts("PASS settings round trip, menu actions, turbo and rotated D-pad");
 puts("PASS three and six button polling, X/Y options and Z menu");
 puts("PASS menu entry, release guards, display selection and Lynx controls");
}
