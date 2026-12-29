set -eu
cd "$(dirname "$0")/.."
mkdir -p build
iverilog -g2012 -DEVERBOY_SE -DEVERBOY_STARTUP_RESET -s board_test -o build/bus rtl/*.sv sim/board.sv
vvp build/bus
