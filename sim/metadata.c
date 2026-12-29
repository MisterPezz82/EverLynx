#include <stdint.h>
#include <assert.h>
#include <string.h>
#include <stdio.h>
typedef uint32_t u32;
typedef uint16_t u16;
typedef uint8_t u8;
#include "../host/cart.h"
static u8 request[600],response[600];
static int sent,readpos,limit,available;
static void send_byte(u8 b){
 request[sent++]=b;
 if(sent==7)limit=available;
}
#define FIFO_FLAGS() (limit-readpos)
#define FIFO_READ() response[readpos++]
#define FIFO_WRITE(x) send_byte(x)
#include "../host/metadata.h"
int main(void){
 const char path[]="/Folder/New Game.LyX";
 u16 n=sizeof(path)-1;
 response[1]=n;memcpy(response+2,path,n);
 response[n+2]=0xa5;response[n+6]=4;response[n+8]=64;
 available=n+16;
 u32 size=0;
 assert(!file_length(&size)&&size==262208 && readpos==available);
 assert(request[4]==0x31&&request[6]==0&&request[9]==0x10&&request[13]==0xd0);
 assert(request[16]==n&&!memcmp(request+17,path,n));
 limit=readpos=sent=0;available=n+9;
 assert(!file_length(&size)&&size==262208);
 limit=readpos=sent=0;available=n+8;
 assert(!strcmp(file_length(&size),"SIZE TIMEOUT"));
 limit=readpos=sent=0;response[n+4]=4;
 assert(!strcmp(file_length(&size),"INFO REJECTED"));
 limit=readpos=sent=available=0;
 assert(file_length(&size));
 puts("PASS read-only FIFO transcript, mixed case path, length, timeout");
}
