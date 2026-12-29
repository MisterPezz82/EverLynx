"""Generate EverBoy VDP startup patterns in unused bootstrap font slots."""
import re,struct
from pathlib import Path
# Adapted from the local EverBoy splash generator.
pal='111 750 333 444 555 666 777 765 750 410 720 740 760 775 321 211'.split()
pic=[bytearray(160) for _ in range(144)]
def box(x,y,w,h,c):
    for line in pic[y:y+h]:line[x:x+w]=bytes([c])*w
def star(x,y,c):
    box(x+3,y,1,7,c);box(x,y+3,7,1,c);box(x+2,y+2,3,3,c);box(x+3,y+3,1,1,6)
# Streaks and stars, with clear space around the branding.
for tx,ty in [(1,1),(18,4),(3,5),(15,1),(1,10),(17,15),(4,15),(14,5)]:
    star(tx*8,ty*8,4 if ty%2 else 10)
for tx,ty in [(0,4),(3,2),(18,1),(5,0),(12,0),(14,3),(2,14),(15,16),(9,16),(12,10),(6,5),(17,10),(0,16)]:
    box(tx*8+2,ty*8+2,2,2,3)
# Racing stripes and bolts.
for side in [False,True]:
    def stripe(x,y,w,h,c):box(160-x-w if side else x,y,w,h,c)
    for j in range(8):
        stripe(40+5-j//2,24+j,7,1,12)
        stripe(40+4-j//2,32+j,5-j//2,1,11)
    stripe(40,30,13,3,12)
    stripe(44,31,5,2,13)
    for x,y,w,c in [(16,26,16,8),(8,30,24,4),(24,34,8,10)]:
        stripe(x,y,w,2,c)
# Cartridge with keyed shoulder, ribbed shell, contacts, face and cheek lights.
for y in range(40):
    inset=2 if y in (0,39) else 1 if y in (1,38) else 0
    box(60+inset,8+y,40-2*inset,1,3)
for y in range(36):
    inset=2 if y==0 else 1 if y in (1,35) else 0
    box(61+inset,8+y,38-2*inset,1,5)
box(62,9,35,1,6)
box(62,10,1,31,6)
box(97,10,2,32,4)
box(95,8,5,5,0);box(94,9,1,5,4);box(95,13,4,1,4)
for y in [11,13,15]:
    box(64,y,6,1,3);box(90,y,4,1,3)
box(71,11,18,5,4);box(72,12,16,3,6)
for i in range(3):box(77+i,12+i,6-i*2,1,8)
box(64,17,32,24,4);box(65,18,30,22,1);box(66,19,28,19,0)
box(66,19,28,2,2)
for x in [71,85]:
    box(x,24,4,6,7);box(x+1,24,2,1,5);box(x,24,2,2,6);box(x+1,30,2,1,8)
for x in [68,87]:box(x,32,5,2,10)
box(76,31,2,2,6);box(82,31,2,2,6);box(78,33,4,1,6)
box(66,42,28,6,2)
for x in range(67,94,4):box(x,43,3,4,11);box(x,43,3,2,13)
# Slanted display type with an extruded bronze edge.
glyphs={'E':[31,16,16,30,16,16,31],'V':[17,17,17,17,17,10,4],
        'R':[30,17,17,30,20,18,17],'B':[30,17,17,30,17,17,30],
        'O':[14,17,17,17,17,17,14],'Y':[17,17,17,10,4,4,4]}
glyphs.update(L=[16,16,16,16,16,16,31],N=[17,25,25,21,19,19,17],X=[17,17,10,4,10,17,17])
for d in [3,2,1,0]:
    for j,ch in enumerate('EVERLYNX'):
        for y in range(21):
            if d:color=14 if j<4 else 9
            elif j<4:color=6 if y<9 else 5 if y<12 else 7 if y<18 else 4
            else:color=13 if y<3 else 12 if y<11 else 11 if y<18 else 10
            for x in range(5):
                if glyphs[ch][y//3] & (16>>x):
                    box(5+j*19+(20-y)//4+x*3,56+y+d,4,1,color)

# Keep 16 KiB EDAPP alignment and decompress into Mega Drive work RAM.
for r in pic:
 for i,c in enumerate(r):
  if c==1:r[i]=15
pal[15]='000'
def chip(light,body):
 return bytes.fromhex("00000000"+"0"+light*6+"0"+("0"+body*6+"0")*4+"03333330"+"00000000")
tiles=[bytes(32),chip('4','2'),chip('D','C')]
cells=[]
for y in range(0,80,8):
 for x in range(0,160,8):
  t=bytes(r[i]*16+r[i+1] for r in pic[y:y+8] for i in range(x,x+8,2))
  if t not in tiles: tiles.append(t)
  cells.append(tiles.index(t))
def md(c):
 r,g,b=map(int,c)
 return r*2+g*32+b*512
art=Path('art')
shell=b''.join((art/('shell.'+ext)).read_bytes() for ext in ['tiles','map','cram'])
assert len(shell)==11584
src=shell+struct.pack('>16H',*map(md,pal))+bytes(cells)+b''.join(tiles)
assert len(src)<24576
out=bytearray()
i=0
while i<len(src):
 pos=len(out)
 out.append(0)
 for bit in range(8):
  if i==len(src):break
  for n in range(min(273,len(src)-i),2,-1):
   j=src.rfind(src[i:i+n],max(0,i-4095),i+n-1)
   if j>=0:
    out[pos]|=1<<bit
    out+=struct.pack('>H',(i-j)*16+min(n,18)-3)
    if n>=18:out.append(n-18)
    i+=n
    break
  else:
   out.append(src[i])
   i+=1
Path('build/packed.bin').write_bytes(struct.pack('>H',len(src))+out)
Path('build/art.raw').write_bytes(src)
print('Art',len(src),'packed',len(out))
