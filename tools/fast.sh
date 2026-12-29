set -eu
cd "$(dirname "$0")/.."
base=$(mktemp -d ~/everlynx.XXXXXX)
echo "$base" >build/simdir
ghdl synth --std=08 -fsynopsys -frelaxed --workdir=build/ghdl --out=verilog --no-formal everlynx >"$base/core.v" 2>"$base/synth.log"
cp sim/run.cpp host/cart.h host/game_db.h "$base/"
cd "$base"
verilator -cc --top-module everlynx -Wno-fatal -Wno-lint -O3 --exe run.cpp core.v --build -j 6 >run.log 2>&1 || { grep -m5 Error run.log;exit 1; }
