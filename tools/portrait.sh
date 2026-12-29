set -eu
cd "$(dirname "$0")/.."
mkdir -p build/portrait
python3 - <<'PY'
from pathlib import Path
a=bytearray(Path("build/private/MEGA/edapp/lyx/app.md").read_bytes())
a.extend(bytes(4194304-len(a)))
a[0x300000:0x302080]=bytes([17])*8320
Path('build/private/shell.bin').write_bytes(a)
PY
for view in cw ccw night off landscape; do
 SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy VIEW=$view timeout 20 mame megadriv -cart build/private/shell.bin -video none -sound none -skip_gameinfo -nothrottle -autoboot_delay 0 -autoboot_script sim/portrait.lua -snapshot_directory build/portrait -cfg_directory build -nvram_directory build -noreadconfig >build/portrait/$view.log 2>&1
 cat build/portrait/$view.log
 grep -q PASS build/portrait/$view.log
 ! grep -q FAIL build/portrait/$view.log || exit 1
done
