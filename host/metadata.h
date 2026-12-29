// Read-only subset of the Mega EverDrive Pro FIFO protocol.
// INC_MODE=0 keeps the fast ROM image at 0x4000. Query only its metadata.
#ifndef FIFO_FLAGS
#define FIFO_FLAGS() IO(0x62)
#define FIFO_READ() IO(0x60)
#define FIFO_WRITE(b) (IO(0x60)=(b))
#endif
static int failed;
static u16 transfer(int send,u16 value){
 if(failed)return 0;
 for(u32 i=0;i<180000;i++){
  u16 flags=FIFO_FLAGS();
  if(flags&0x2000)break;
  if(send){if(flags&0x1000)continue;FIFO_WRITE(value&255);return 0;}
  if(flags&0x7ff)return FIFO_READ()&255;
 }
 failed=1;return 0;
}
static void tx(u16 b){transfer(1,b);}
static u16 rx(void){return transfer(0,0);}
static u16 rx16(void){u16 h=rx();return (h<<8)|rx();}
static void cmd(u16 b){tx(0x2b);tx(0xd4);tx(b);tx(b^255);}
static const char *file_length(u32 *size){
 u8 path[512];
 failed=0;
 tx(0);tx(0);
 for(u16 i=0;i<2048 && (FIFO_FLAGS()&0x7ff);i++)(void)rx();
 cmd(0x31);tx(0);
 u16 n=rx16();
 if(failed||!n||n>=sizeof path)return "PATH ERROR";
 for(u16 i=0;i<n;i++)path[i]=rx();
 cmd(0x10);
 if(rx16()!=0xa500||failed)return "PATH ERROR";
 if(!suffix(path,n))return "NOT A LYNX FILE";
 cmd(0xd0);tx(n>>8);tx(n);
 for(u16 i=0;i<n;i++)tx(path[i]);
 u16 result=rx();
 if(failed)return "INFO TIMEOUT";
 if(result)return "INFO REJECTED";
 u32 hi=rx16();*size=(hi<<16)|rx16();
 if(failed)return "SIZE TIMEOUT";
 // Only the size is required. Drain the optional record tail when present.
 for(u16 i=0;i<5;i++)(void)rx();
 n=rx16();
 if(n>512)return "BAD INFO RECORD";
 while(n--)(void)rx();
 return 0;
}
