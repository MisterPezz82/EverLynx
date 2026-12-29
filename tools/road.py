# Local 160x102 MAME captures. Keep all pixel data under ignored build/.
from pathlib import Path
from PIL import Image
d=Path('build/road')
miss=frames=0
with (d/'input.hex').open('w') as f:
 for n in range(930,3001,30):
  im=Image.open(d/f'road{n}.png').convert('RGB')
  assert im.size==(160,102)
  pixels=[(r>>4)*256+(g>>4)*16+(b>>4) for r,g,b in im.get_flattened_data()]
  if len(set(x&0xeee for x in pixels))<=16:continue
  seen={0}
  for x in pixels:
   c=x&0xeee
   if len(seen)<16:seen.add(c)
   if c not in seen:miss+=1
   print(f'{x:03x}',file=f)
  frames+=1
print(frames,'overflow frames,',miss,'previously black pixels')
