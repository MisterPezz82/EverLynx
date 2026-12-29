set -eu
cd "$(dirname "$0")/.."
root=${QUARTUS_SANDBOX:-/opt/everboy-tools}
if command -v quartus_sh >/dev/null; then root=${TMPDIR:-/tmp}; fi
p=$(mktemp -d "$root/everlynx-board.XXXXXX")
mkdir -p build "$p/build/quartus-se"
echo "$p" >build/board-path
python3 tools/prepare.py
cp -r build/rtl fpga "$p/"
cp rtl/*.sv rtl/everlynx.vhd "$p/rtl/"
{
 echo 'set_global_assignment -name VERILOG_MACRO "EVERBOY_SE=1"'
 echo 'set_global_assignment -name VERILOG_MACRO "EVERBOY_STARTUP_RESET=1"'
 echo 'set_global_assignment -name VHDL_INPUT_VERSION VHDL_2008'
 echo 'set_global_assignment -name SDC_FILE lynx.sdc'
 grep VHDL_FILE upstream/files.qip |sed 's|rtl/|../rtl/|'
 echo 'set_global_assignment -name VHDL_FILE ../rtl/everlynx.vhd'
 for f in rtl/*.sv;do echo "set_global_assignment -name SYSTEMVERILOG_FILE ../$f";done
} >>"$p/fpga/mega-pro.qsf"
compile(){
 if command -v quartus_sh >/dev/null; then
  (cd "$p/fpga" && quartus_sh --64bit --flow compile mega-pro)
 else
  proot -R "$root/rootfs" -b "$p:/build" -w /build/fpga /bin/bash -c 'export QUARTUS_ROOTDIR=/opt/intelFPGA/quartus QUARTUS_64BIT=1; /opt/intelFPGA/quartus/bin/quartus_sh --64bit --flow compile mega-pro'
 fi
}
compile >build/board.log 2>&1 || { grep -m6 Error build/board.log;exit 1; }
mkdir -p build/board
cp "$p"/build/quartus-se/mega-pro.{rbf,fit.summary,sta.summary} build/board/
cat build/board/*summary
