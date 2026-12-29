// Synthetic Lynx firmware. Issue 93C46 commands using only CPU registers.
#include "Vsave_cpu.h"
#include <cstdio>
#include <array>
#include <cassert>
#include <initializer_list>
using Byte=unsigned char;
int main(){
 Vsave_cpu c;
 std::array<Byte,65536> ram{};
 std::array<unsigned short,2048> brm{};
 for(int mode=0;mode<3;mode++)for(int fast=0;fast<=1;fast++) for(int reload=0;reload<=1;reload++){
  ram.fill(0);
  if(!reload)brm.fill(0);
  std::array<Byte,512> code{};
  int pc=0;
  auto emit=[&](std::initializer_list<int> bytes){for(auto x:bytes)code.at(pc++)=x;};
  auto reg=[&](int a,int v){emit({0xa9,v,0x8d,a,0xfd});};
  auto step=[&](){for(int i=0;i<4;i++)emit({0xad,0xb2,0xfc});};
  auto bits=[&](int value,int n){
   for(int i=n-1;i>=0;i--)emit({0x20,(value>>i)&1?0x20:0x00,0xff});
  };
  // Each command starts with counter 128. Reset via SYSCTL1 then read RCART0.
  auto begin=[&](){emit({0x20,0x40,0xff});};
  // Each section of the synthetic cartridge has a distinct byte.
  // The same reads with AUDIN disabled must stay on the lower bank.
  reg(0x8a,16);reg(0x87,3);reg(0x87,2);
  for(int high=0;high<3;high++){
   reg(0x8b,high==1?16:0);
   emit({0xad,0xb2,0xfc,0x8d,high,5});
   if(mode==2)emit({0xad,0xb3,0xfc,0x8d,high+4,5});
  }
  if(!reload){
   begin();bits(0x130,9); // EWEN
   begin();bits(0x145,9);bits(0xc57a,16); // write word 5
  }
  begin();bits(0x185,9); // read word 5
  reg(0x8a,0);emit({0xa2,0});int loop=pc;
  step();emit({0xad,0x8b,0xfd,0x9d,0x00,0x03,0xe8,0xe0,16});
  emit({0xd0,loop-pc-2,0xa9,0x55,0x8d,0,4,0x80,0xfe});
  assert(pc<256);
  for(int i=0;i<2;i++){pc=256+i*32;reg(0x8b,i*16);step();emit({0x60});}
  pc=320;reg(0x8a,16);reg(0x87,3);reg(0x87,2);
  emit({0xa2,128,0xad,0xb2,0xfc,0xca,0xd0,0xfa,0x60});
  pc=384;emit({0x4c,0,0xfe});code[509]=0xfe;
  int delay=0,edges=0;
  auto tick=[&](){
   c.clk=0;c.ram_q=ram[c.ram_a];c.din=brm[c.addr];c.cart_ack=delay==1;c.eval();
   if(delay)--delay;
   if(c.cart_read){
    assert(c.cart_addr<524288);
    c.cart_byte=0x50+(c.cart_addr>>17);delay=6;
   }
   if(c.ram_write)ram[c.ram_a]=c.ram_d;
   if(c.we)brm[c.addr]=c.data;
   bool last=c.sk;
   c.clk=1;c.eval();if(!last && c.sk && c.cs)edges++;
  };
  c.reset=1;c.fast=fast;c.boot_write=1;
  for(int i=0;i<512;i++){c.load_address=i;c.md_word=code[i];tick();}
  c.boot_write=0;c.header_write=1;
  c.size=mode==2?131072:262144;
  int hdr[]={mode!=0,1,mode==2?2:4,mode==2?2:0};
  for(int i=0;i<4;i++){c.load_address=i*2;c.md_word=hdr[i];tick();}
  c.header_write=0;for(int i=0;i<128;i++)tick();c.reset=0;
  for(int i=0;i<500000 && !ram[1024];i++)tick();
  int v=0;for(int i=0;i<16;i++)v=v*2+((ram[768+i]>>4)&1);
  printf("CPU turbo=%d reload=%d edges=%d brm=%04x %04x read=%04x done=%02x\n",fast,reload,edges,brm[10],brm[11],v,ram[1024]);
  printf("AUDIN mode %d data %02x %02x %02x / %02x %02x %02x\n",mode,
   ram[1280],ram[1281],ram[1282],ram[1284],ram[1285],ram[1286]);
  for(int i=0;i<3;i++){
   int expected=0x50+((mode && i==1)?2:0);
   if(ram[1280+i]!=expected || (mode==2 && ram[1284+i]!=expected+1))return 1;
  }
  if(v!=0xc57a || ram[1024]!=0x55 || brm[10]!=0xe5c5 || brm[11]!=0xe57a)return 1;
 }
 puts("PASS CPU AUDIN disabled, single and dual banks plus EEPROM write, read, reset and reload");
}
