#include "Veverlynx.h"
#include <vector>
#include "Veverlynx___024root.h"
#include <fstream>
#include <cstdio>
#include <array>
#include <cstdint>
using byte=unsigned char;
using u8=uint8_t;
using u16=uint16_t;
using u32=uint32_t;
#include "cart.h"
std::vector<byte> load(char* path){
 std::ifstream s(path,std::ios::binary);return {std::istreambuf_iterator<char>(s),{}};
}
int main(int argc,char**argv){
 if(argc!=4)return 2;
 auto boot=load(argv[1]),rom=load(argv[2]);
 if(boot.size()!=512||rom.size()>524352)return 2;
 Cart cart;
 if(auto why=parse_cart(&cart,rom.data(),rom.size())){fprintf(stderr,"%s\n",why);return 2;}
 rom.erase(rom.begin(),rom.begin()+cart.offset);
 u32 crc=~0u;
 for(auto v:rom){crc^=v;for(int i=0;i<8;i++)crc=(crc>>1)^((crc&1)?0xedb88320u:0u);}
 identify_cart(&cart,~crc);
 rom.resize(cart.padded,255);
 printf("CRC=%08x page=%x/%x rotation=%d warnings=%x\n",cart.crc,cart.page0,cart.page1,cart.automatic,cart.warnings);
 Veverlynx c;
 std::array<byte,65536> ram{};
 std::array<unsigned short,16320> frame{};
 unsigned last=~0u; int ms=0;
 int delay=0,reads=0,writes=0,pixels=0,lit=0;
 auto tick=[&]{
 c.clk64=0;c.ram_q=ram[c.ram_a];c.cart_ack=(delay==1);c.eval();
 if(delay)delay--;
 if(c.ram_write){ram[c.ram_a]=c.ram_d;writes++;}
 if(c.cart_read){
 if(delay||c.cart_addr>=rom.size()){fprintf(stderr,"Invalid cart read %x\n",c.cart_addr);exit(3);}
 if(reads<20||c.cart_addr!=last+1||reads%128==0) {
 printf("t=%d read=%d addr=%05x pc=%04x\n",ms,reads,c.cart_addr,c.rootp->everlynx__DOT__core__DOT__icpu__DOT__pc);fflush(stdout);}
 last=c.cart_addr;
 c.cart_byte=rom[c.cart_addr];reads++;delay=6;
 }
 if(c.pixel_write){frame.at(c.pixel_addr)=c.rgb;pixels++;lit+=c.rgb!=0;}
 c.clk64=1;c.eval();
 };
 c.reset=1;c.file_size=cart.page0*256u;c.boot_write=1;
 for(int i=0;i<512;i++){c.load_address=i;c.md_word=boot[i];tick();}
 c.boot_write=0;
 c.header_write=1;
 const int setup[]={0,1,cart.page0>>8,cart.page1>>8};
 for(int i=0;i<4;i++){c.load_address=i*2;c.md_word=setup[i];tick();}
 c.header_write=0;
 for(int i=0;i<128;i++)tick();c.reset=0;
 for(ms=1;ms<=atoi(argv[3]);ms++){
 for(int i=0;i<64000;i++)tick();
 if(ms%50==0||ms==1||ms==atoi(argv[3])){
 printf("pc=%04x ",c.rootp->everlynx__DOT__core__DOT__icpu__DOT__pc);printf("%d ms reads %d writes %d pixels %d nonblack %d\n",ms,reads,writes,pixels,lit);fflush(stdout);if(lit>50000)break;}
 }
 return reads>32&&writes>32&&lit>100?0:1;
}

