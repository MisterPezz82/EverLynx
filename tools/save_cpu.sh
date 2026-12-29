set -eu
cd "$(dirname "$0")/.."
base=$(mktemp -d ~/everlynx-save.XXXXXX)
echo "$base" >build/save-simdir
ghdl synth --std=08 -fsynopsys -frelaxed --workdir=build/ghdl --out=verilog --no-formal everlynx >"$base/core.v" 2>"$base/synth.log"
cp sim/save_cpu.* rtl/lynx_eeprom.sv "$base/"
cd "$base"
verilator -cc --top-module save_cpu -Wno-fatal -Wno-lint --exe save_cpu.cpp core.v lynx_eeprom.sv save_cpu.sv --build -j 6 >compile.log 2>&1 || { tail -20 compile.log;exit 1; }
obj_dir/Vsave_cpu
