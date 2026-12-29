set -eu
cd "$(dirname "$0")/.."
python3 - <<'PY'
from pathlib import Path
import zipfile
with zipfile.ZipFile('build/private/builder-test.zip') as z:
 assert len(z.namelist())==6 and z.testzip() is None
 for name in z.namelist(): assert z.read(name)==(Path('build/private')/name).read_bytes()
print('PASS 6 files in browser archive')
a=bytearray((Path('build/private/MEGA/edapp/lyx/app.md')).read_bytes())
a.extend(bytes(4194304-len(a)))
a[16384:16394]=b'LYNX'+bytes([0,2,0,0,1,0])
a[16384+60]=0x83
Path('build/private/loader.bin').write_bytes(a)
PY
for r in 0 1 2;do
 SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy ROTATE=$r timeout 18 mame megadriv -cart build/private/loader.bin -video none -sound none -skip_gameinfo -nothrottle -autoboot_delay 0 -autoboot_script sim/loader.lua -snapshot_directory build -cfg_directory build -nvram_directory build -noreadconfig >build/loader$r.log 2>&1
 cat build/loader$r.log
 grep -q 'PASS launcher' build/loader$r.log
done

# Declare two 256 KiB halves and a 93C46, checking the same mapping as raw.
python3 - <<'PY'
from pathlib import Path
p=Path('build/private/loader.bin')
a=bytearray(p.read_bytes())
a[16384+5]=4
a[16384+59:16384+61]=bytes([1,1])
p.write_bytes(a)
PY
SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy ROTATE=0 FAULT=headered timeout 18 mame megadriv -cart build/private/loader.bin -video none -sound none -skip_gameinfo -nothrottle -autoboot_delay 0 -autoboot_script sim/loader.lua -snapshot_directory build -cfg_directory build -nvram_directory build -noreadconfig >build/headered.log 2>&1
cat build/headered.log
grep -q 'PASS launcher' build/headered.log
# Synthetic raw image. Script the mapper response, including transient and permanent ID failures.
python3 - <<'PY'
from pathlib import Path
p=Path('build/private/loader.bin')
a=bytearray(p.read_bytes())
a[16384:16384+64]=bytes(64)
p.write_bytes(a)
PY
for f in 95a1ea09 6be0e860 7f0ec7ad 139f301d 2393135f 6eb659d7 fbfc0f05 277f82c2 67e5bdba 6867e80c a53649f1 0271b6e9 bad missing;do
 case "$f" in 7f0ec7ad|a53649f1) r=1;; 0271b6e9) r=2;; *) r=0;; esac
 SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy ROTATE=$r FAULT=$f timeout 18 mame megadriv -cart build/private/loader.bin -video none -sound none -skip_gameinfo -nothrottle -autoboot_delay 0 -autoboot_script sim/loader.lua -snapshot_directory build -cfg_directory build -nvram_directory build -noreadconfig >build/fault$f.log 2>&1
 cat build/fault$f.log
 case "$f" in
   bad|missing) grep -q "PASS refused.*$f" build/fault$f.log;;
   *) grep -q 'PASS launcher' build/fault$f.log;;
 esac
done
