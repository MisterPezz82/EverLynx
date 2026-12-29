set -eu
cd "$(dirname "$0")/.."
flags="--std=08 -fsynopsys -frelaxed --workdir=build/ghdl"
gcc -Wall -Werror sim/normalize.c -o build/normalize
build/normalize <"${1:?Provide a cartridge path}" >build/normalized.bin
ghdl -a $flags sim/boot_test.vhd
ghdl -r $flags boot_test -gbios="${2:?Provide a BIOS path}" -gcart=build/normalized.bin -gduration_ms="${3:-80}" --ieee-asserts=disable --assert-level=error
