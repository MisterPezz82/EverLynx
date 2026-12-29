set -eu
cd "$(dirname "$0")/.."
bios=${1:?Supply local 512-byte BIOS path}
bash tools/link.sh
python3 - "$bios" <<'PY'
from pathlib import Path
import sys,struct,shutil
boot=Path(sys.argv[1]).read_bytes()
app=bytearray(Path('build/launcher.bin').read_bytes())
print('Launcher bytes',len(app))
assert len(boot)==512 and len(app)<=0x3e00
assert struct.unpack_from('>II',app)==(0xfffffc,512)
assert app[-2:]==bytes(2)
struct.pack_into('>H',app,len(app)-2,-sum(x for x, in struct.iter_unpack('>H',app[1024:]))&65535)
app.extend(b'\xff'*(0x3e00-len(app)))
app.extend(boot)
struct.pack_into('>H',app,0x18e,sum(x for x, in struct.iter_unpack('>H',app[512:]))&65535)
dest=Path('build/private/MEGA/edapp/lnx')
dest.mkdir(parents=True,exist_ok=True)
(dest/'app.md').write_bytes(app)
(dest/'config.txt').write_bytes(b'INC_MODE=0\r\nEXE_MODE=1\r\nBRM_SIZE=1\r\n')
shutil.copyfile('build/board/mega-pro.rbf',dest/'mapper.rbf')
other=dest.parent/'lyx'
other.mkdir(exist_ok=True)
for name in ['app.md','config.txt','mapper.rbf']:
 shutil.copyfile(dest/name,other/name)
print('Local only, app.md contains the supplied BIOS.',dest)
PY
