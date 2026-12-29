#include <assert.h>
static unsigned active,received,releases,requested_view,expected_bank;
static u16 available(void){return active;}
static void layout(u16 big,u16 page){assert((big&3)!=1);expected_bank=0;assert(!received);requested_view=0;}
static void dma(u32 src,u16 v,u16 n){
 assert(src==(requested_view?0x310000:0x300000)+2*received);
 assert(v==(expected_bank?0x6000:0x3000)+2*received && n<=2080);
 received+=n;
}
static void complete(u16 page){
 assert(page==expected_bank);if(!requested_view)expected_bank^=1;
 assert(received==(requested_view?16640:4160));
 received=active=0;releases++;
}
