#include <stdio.h>
#include <stdint.h>
typedef uint32_t u32;
typedef uint16_t u16;
typedef uint8_t u8;
#include "../host/cart.h"
static u8 data[524353];
int main(void){
 Cart c;
 size_t n=fread(data,1,sizeof data,stdin);
 if(ferror(stdin))return 1;
 const char *error=parse_cart(&c,data,n);
 if(error){fprintf(stderr,"%s\n",error);return 1;}
 u32 crc=~0u;
 for(size_t i=c.offset;i<n;i++){
  crc^=data[i];for(int j=0;j<8;j++)crc=(crc>>1)^((crc&1)?0xedb88320:0);
 }
 identify_cart(&c,~crc);
 fprintf(stderr,"CRC=%08x banks=%x/%x orientation=%d warnings=%x\n",c.crc,c.page0,c.page1,c.automatic,c.warnings);
 // Private simulation transport: two page-size bytes followed by raw bytes.
 putchar(c.page0>>8);putchar(c.page1>>8);
 fwrite(data+c.offset,1,c.bytes,stdout);
 for(u32 i=c.bytes;i<c.padded;i++)putchar(255);
 return ferror(stdout);
}
