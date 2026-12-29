#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
bash tools/test.sh
for t in tiles video readout; do
  iverilog -g2012 -s "${t%s}_test" -o build/"$t" rtl/lynx_tiles.sv rtl/lynx_video.sv rtl/lynx_readout.sv rtl/video_port.sv sim/"$t".sv
  vvp build/"$t"
done
bash tools/host.sh
bash tools/bus.sh
