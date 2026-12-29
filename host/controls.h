// Raw MD pad bits: up down left right B C A Start.
typedef struct {u16 held,menu,bezel,prev,wait_release,row,orientation,turbo,save,choice,automatic,warnings;} Controls;
// Two ASCII digits in the app header. Saved per-game values take priority.
static inline void core_options(Controls *s,u16 w){
 s->bezel=(w>>8)-'0';
 if(s->bezel>2)s->bezel=0;
 s->turbo=(w&255)=='1';
}
static inline u16 setting_word(const Controls *s){
 u16 v=(s->bezel!=0)|(s->choice<<1)|(s->turbo<<3);
 return 0xa500|((v^(s->bezel==2?5:15))<<4)|v;
}
static inline void restore(Controls *s,u16 w,u16 automatic){
 s->automatic=automatic;s->choice=AUTO;
 u16 tag=((w>>4)^w)&15;
 if((w>>8)==0xa5 && (tag==15 || (tag==5 && (w&1)))){
  s->bezel=tag==5?2:w&1;s->choice=(w>>1)&3;s->turbo=(w>>3)&1;
 }
 s->orientation=resolve_rotation(s->choice,automatic);
}
static inline u16 run_flags(const Controls *s){
 return 1|(s->turbo<<2)|(s->orientation?8:0);
}
static u16 controls(Controls *s,u16 raw){
 u16 six=raw&SIX;
 raw&=~SIX;
 u16 pressed=raw & ~s->prev;
 s->prev=raw;
 if(s->wait_release){
  if(!raw)s->wait_release=0;
  return 0;
 }
 if(s->menu){
  if(pressed&3)s->row=(s->row+((pressed&1)?3:1))&3;
  if(pressed&12){
   if(s->row==0){s->bezel+=(pressed&4)?2:1;if(s->bezel>=3)s->bezel-=3;}
   if(s->row==1){
    static const u8 next[]={FORCE_NONE,ANTICLOCKWISE,AUTO,CLOCKWISE};
    static const u8 back[]={ANTICLOCKWISE,FORCE_NONE,CLOCKWISE,AUTO};
    s->choice=((pressed&4)?back:next)[s->choice];
    s->orientation=resolve_rotation(s->choice,s->automatic);
   }
   if(s->row==2)s->turbo^=1;
   s->save=0;
  }
  if(s->row==3 && (pressed&16)){s->save=1;return 0;}
  if(pressed&176){s->menu=0;s->wait_release=1;}
  return 0;
 }
 if(six){
  s->held=0;
  if(pressed&KEY_Z){s->menu=1;s->wait_release=1;return 0;}
 }else if(raw==64){
  if(++s->held==45){
   s->held=0;s->menu=1;s->wait_release=1;
  }
 }else s->held=0;
 u16 joy=(raw&63)|((raw&128)<<1);
 if(six)joy|=((raw&KEY_X)>>4)|((raw&KEY_Y)>>2);
 else if(raw&64)joy=(joy&~12)|((raw&12)<<4);
 if(s->orientation){
  u16 d=joy&15;
  joy=(joy&~15)|(s->orientation==CLOCKWISE?
   ((d&3)<<2)|((d&4)>>1)|((d&8)>>3):
   ((d&12)>>2)|((d&1)<<3)|((d&2)<<1));
 }
 return joy;
}
