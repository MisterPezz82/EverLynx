static void unpack(unsigned char *out,const unsigned char *p){
 unsigned char *end=out+256*p[0]+p[1];p+=2;
 while(out<end){
  unsigned flags=*p++;
  for(unsigned i=0;i<8 && out<end;i++,flags>>=1){
   if(flags&1){
    unsigned w=256*p[0]+p[1];p+=2;
    const unsigned char *q=out-(w>>4);
    unsigned n=(w&15)+3;
    if(n==18)n+=*p++;
    for(;n;n--)*out++=*q++;
   }else *out++=*p++;
  }
 }
}
