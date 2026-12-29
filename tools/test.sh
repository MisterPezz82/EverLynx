set -eu
cd "$(dirname "$0")/.."
python3 tools/prepare.py
mkdir -p build/ghdl
flags="--std=08 -fsynopsys -frelaxed --workdir=build/ghdl"
for file in $(awk '/VHDL_FILE/{print $NF}' upstream/files.qip |tr -d '\r');do
 src=build/$file
 case $file in
 rtl/dpram.vhd) src=sim/dpram.vhd;;
 rtl/overlay.vhd) sed -e '/i_pixel_out_x .*: in/s/2047/159/' -e '/i_pixel_out_y .*: in/s/1023/101/' "$src" >build/overlay.vhd;src=build/overlay.vhd;;
 rtl/statemanager.vhd) sed '/savestate_number .*: in/s/integer;/integer range 0 to 3;/' "$src" >build/statemanager.vhd;src=build/statemanager.vhd;;
 esac
 ghdl -a $flags "$src"
done
ghdl -a $flags rtl/everlynx.vhd sim/smoke.vhd
ghdl -r $flags smoke --ieee-asserts=disable --assert-level=error
ghdl -r $flags smoke -gfast=true --ieee-asserts=disable --assert-level=error
ghdl -r $flags smoke -gdual=true --ieee-asserts=disable --assert-level=error
