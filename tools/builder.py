"""Build the offline web page from BIOS-free linker output."""
from pathlib import Path
from zipfile import ZipFile,ZIP_STORED
import base64,io,struct
b=Path('build')
app=bytearray((b/'launcher.bin').read_bytes())
assert 1024<len(app)<=0x3e00 and app[-2:]==bytes(2)
struct.pack_into('>H',app,len(app)-2,-sum(x for x, in struct.iter_unpack('>H',app[1024:]))&65535)
app.extend(b'\xff'*(0x3e00-len(app)))
app.extend(bytes(512))
buf=io.BytesIO()
with ZipFile(buf,'w',ZIP_STORED) as z:
 for ext in ['lnx','lyx']:
  root='MEGA/edapp/'+ext+'/'
  z.writestr(root+'app.md',app)
  z.writestr(root+'config.txt',b'INC_MODE=0\r\nEXE_MODE=1\r\nBRM_SIZE=1\r\n')
  z.writestr(root+'mapper.rbf',(b/'board/mega-pro.rbf').read_bytes())
raw=buf.getvalue()
indexes=[]
central=z.start_dir
for entry in z.infolist():
 assert raw[central:central+4]==b'PK\x01\x02'
 if entry.filename.endswith('/app.md'):
  start=entry.header_offset+30+len(entry.filename)
  assert raw[start:start+len(app)]==app
  indexes.append([start,entry.header_offset+14,central+16])
 central+=46+len(entry.filename)
assert len(indexes)==2
template=Path('tools/builder.html').read_text(encoding='utf-8')
html=template.replace('@ARCHIVE@',base64.b64encode(raw).decode()).replace('@INDEXES@',str(indexes))
(b/'EverLynx-Builder.html').write_text(html,encoding='utf-8')

