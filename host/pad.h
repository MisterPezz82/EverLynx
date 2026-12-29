// TH starts and ends high. The pad resets its phase between frames.
#define SIX 4096
#define KEY_X 1024
#define KEY_Y 512
#define KEY_Z 256
static u16 buttons(void){
 u16 high=sample(64);
 u16 low=sample(0);
 sample(64);
 sample(0);
 sample(64);
 u16 id=sample(0);
 u16 extra=sample(64);
 u16 end=sample(0);
 sample(64);
 u16 raw=(~high&63)|((~low&48)<<2);
 // Verify both ID phases so Up+Down cannot spoof a six-button pad.
 if(!(id&15) && (end&15)==15)
  raw|=SIX|((~extra&7)<<8);
 return raw;
}
