"""Generate EverLynx shell tiles, name table and CRAM. Index 0 is transparent."""
from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
import struct,math
D=Path('art');D.mkdir(exist_ok=True)
# Native Mega Drive 3-bit channels.
C=['000','000','111','112','222','223','333','444','555','777','710','730','750','642','067','377']
pal=[tuple(int(x)*255//7 for x in p) for p in C]
im=Image.new('P',(320,224),1);im.putpalette(bytes(x for t in pal for x in t))
d=ImageDraw.Draw(im);d.fontmode='1'
def box(x,y,w,h,r,col):d.rounded_rectangle((x,y,x+w-1,y+h-1),radius=r,fill=col)
def line(x,y,X,Y,c):d.line((x,y,X,Y),c)
def text(x,y,t,n=8,c=8,font='consolab'):
 f=ImageFont.truetype('C:/Windows/Fonts/'+font+'.ttf',n)
 d.text((x,y),t,fill=c,font=f,anchor='mt')
def disk(x,y,r,c):d.ellipse((x-r,y-r,x+r,y+r),fill=c)
# Lynx I. A front elevation with compressed grips for the MD's 40-cell mode.
def poly(p,c):d.polygon(p,fill=c)
def arc(x,y,r,start,end,c):d.arc((x-r,y-r,x+r,y+r),start,end,fill=c)
def screw(x,y):
 disk(x,y,2,7);disk(x,y-1,2,4);disk(x,y-1,1,1)
def small(x,y):
 box(x-8,y-4,17,10,4,7);box(x-8,y-5,17,10,4,4)
 box(x-7,y-4,15,8,4,1);box(x-6,y-4,13,6,3,2)
 line(x-4,y-3,x+4,y-3,6);line(x-5,y-2,x+5,y-2,4)
def button(x,y):
 disk(x,y+1,11,7);disk(x,y,11,4);disk(x,y,11,1)
 disk(x,y-1,10,2);disk(x,y-2,9,1)
 arc(x,y-2,9,206,263,4);arc(x,y-2,8,211,244,6)
 arc(x,y-1,10,23,139,6);arc(x,y-1,9,34,129,8)
 arc(x,y-1,9,54,111,9);arc(x,y-1,8,64,107,7)
def body(offset,col):
 # Slightly bowed top, sculpted ends and two low feet.
 pts=[(0,89),(2,71),(6,54),(12,40),(20,31),(29,25),(40,22),(56,22),(96,26),(160,27)]
 pts+= [(319-x,y) for x,y in reversed(pts)]
 pts+=[(319-x,216-y) for x,y in pts]
 poly([(x,y+offset) for x,y in pts],col)
body(10,2);body(8,4);body(3,2);body(1,8);body(0,7);body(-1,6)
for x in (51,267):
 line(x,22,x,192,4);line(x+1,23,x+1,192,7)
 line(x,195,x,201,2)
for x in (85,234):
 for y in (31,184):screw(x,y)
# Raised central plinth and inset glass
box(68,36,184,146,2,2);box(68,34,184,146,1,7)
box(69,35,182,144,0,6);box(75,36,170,142,0,1)
line(76,37,243,37,2)
box(78,54,164,108,0,4);box(79,55,162,106,0,2)
line(78,161,241,161,6);box(80,56,160,104,0,0)
# Custom gold slashed wordmark
for pts in [
 [(0,0),(5,0),(5,7),(15,7),(15,10),(0,10)],
 [(12,0),(18,0),(23,4),(28,0),(34,0),(25,7),(25,10),(20,10),(20,7)],
 [(35,10),(35,0),(39,0),(50,7),(50,0),(54,0),(54,10),(50,10),(39,4),(39,10)],
 [(56,0),(64,0),(68,3),(74,0),(80,0),(72,5),(81,10),(73,10),(68,7),(62,10),(56,10),(64,5)],
 [(54,4),(82,6),(71,6)]]:
 poly([(119+x,41+y) for x,y in pts],12)
line(175,46,200,46,1)
text(160,166,'ATARI',10,8,'ariblk')
# D-pad in recessed circular well
disk(27,109,25,7);disk(27,108,25,4);disk(27,108,24,2)
disk(28,108,19,1);arc(28,108,20,5,165,6)
for dy,c in [(2,7),(1,4),(0,1),(-1,2)]:
 box(10,102+dy,37,13,3,c);box(22,90+dy,13,37,3,c)
line(24,89,32,89,6);line(12,101,20,101,6);line(36,101,44,101,6)
def micro(x,y,t):
 font={'O':'75557','N':'57775','F':'74644','P':'75744','T':'72222',
       '1':'26227','2':'71747','A':'25755','U':'55557','S':'74717','E':'74647'}
 for n,ch in enumerate(t):
  for row,value in enumerate(font[ch]):
   for j in range(3):
    if int(value)&(4>>j):im.putpixel((x-2*len(t)+4*n+j,y+row),12)
for y,t in [(92,'ON'),(123,'OFF')]:
 small(61,y);micro(61,y-12,t)
for y,t in [(83,'OPT 1'),(108,'PAUSE'),(133,'OPT 2')]:
 small(258,y);micro(258,y-12,t.replace(' ',''))
line(247,82,247,134,8);line(248,108,249,108,8)
# Mirrored pairs of glossy action buttons and single perforated speaker
for y,letters in [(57,'BA'),(159,'AB')]:
 for x,ch in zip([280,304],letters):
  button(x,y);text(x-4,y-20 if y==57 else y+14,ch,8,12)
for j in range(18):
 for i in range(11):
  if (i in (0,10) and j in (0,17)):continue
  x=271+4*i+(j%2);y=74+j*4
  line(x,y+1,x+1,y+1,7);line(x,y,x+1,y,1)
tiles=[bytes(32)];names=bytearray()
for y in range(0,224,8):
 for x in range(0,320,8):
  t=bytes(im.getpixel((i,j))*16+im.getpixel((i+1,j)) for j in range(y,y+8) for i in range(x,x+8,2))
  if t not in tiles:tiles.append(t)
  names+=struct.pack('>H',tiles.index(t))
(D/'shell.tiles').write_bytes(b''.join(tiles));(D/'shell.map').write_bytes(names)
(D/'shell.cram').write_bytes(b''.join(struct.pack('>H',int(b)*512+int(g)*32+int(r)*2) for r,g,b in C))
print(len(tiles),'tiles',len(tiles)*32,'bytes')
im.save(D/'shell.png')
preview=im.copy();d=ImageDraw.Draw(preview);d.fontmode='1'
box(80,57,160,102,0,3)
for j in range(12):
 for i in range(20):
  if (i+j)%2:box(80+i*8,60+j*8,8,8,0,5)
box(96,84,128,48,6,1);text(160,93,'EVERLYNX',17,12,'arialbi');text(160,115,'VIDEO TEST   160 x 102',8,8)
preview.resize((960,672),Image.Resampling.NEAREST).save(D/'preview.png')

# Optional legacy test assets are generated only on explicit request.
import sys
if '--test-assets' in sys.argv:
 for y in range(0,224,8):
  for x in range(0,320,8):
   t=bytes(preview.getpixel((i,j))*16+preview.getpixel((i+1,j)) for j in range(y,y+8) for i in range(x,x+8,2))
   if t not in tiles:tiles.append(t)
   if x==0 and y==0:plane=bytearray()
   plane+=struct.pack(">H",tiles.index(t))
  plane+=bytes(48)
 assert len(tiles)*32<0xc000
 Path("build/test.tiles").write_bytes(b"".join(tiles))
 Path("build/test.map").write_bytes(plane)
