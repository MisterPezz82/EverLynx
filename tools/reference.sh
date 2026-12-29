# Compare the stock Lynx RAM pipeline with the external port. Only add probes.
set -eu
cd "$(dirname "$0")/.."
python3 tools/prepare.py
mkdir -p build/ref
python3 - <<'PY'
from pathlib import Path
s=Path('build/rtl/memorymux.vhd').read_text()
stock=Path('upstream/rtl/memorymux.vhd').read_text()
s=s[:s.index('   -- 16 MHz')]+"""   ram_a<=RAM_address;
   ram_d<=RAM_dataWrite;
   ram_write<=ce and RAM_WE_muxed;
   ram_drive<='0';
"""+stock[stock.index('   iram: entity'):]
Path('build/ref/memorymux.vhd').write_text(s)
PY
flags="--std=08 -fsynopsys -frelaxed --workdir=build/ref"
for file in $(awk '/VHDL_FILE/{print $NF}' upstream/files.qip |tr -d '\r');do
 src=upstream/$file
 case $file in
 rtl/dpram.vhd) src=sim/dpram.vhd;;
 rtl/overlay.vhd|rtl/statemanager.vhd) src=build/${file#rtl/};;
 rtl/memorymux.vhd) src=build/ref/memorymux.vhd;;
 rtl/lynxTop.vhd) src=build/rtl/lynxTop.vhd;;
 esac
 ghdl -a $flags "$src"
done
ghdl -a $flags rtl/everlynx.vhd
base=$(mktemp -d ~/everlynxref.XXXXXX)
echo "$base" >build/refdir
ghdl synth $flags --out=verilog --no-formal everlynx >"$base/core.v" 2>"$base/synth.log"
cp sim/run.cpp host/cart.h host/game_db.h "$base/"
cd "$base"
verilator -cc --top-module everlynx -Wno-fatal -Wno-lint -O3 --exe run.cpp core.v --build -j 6 >run.log 2>&1 || { grep -m5 error run.log;exit 1; }
