set -eu
cd "$(dirname "$0")/.."
mkdir -p build
python3 tools/brand.py
gcc -Wall -Werror sim/metadata.c -o build/meta
build/meta
gcc -Wall -Werror sim/cart.c -o build/cart_test
build/cart_test
gcc -Wall -Werror sim/controls.c -o build/check_controls
build/check_controls
gcc -Isim -Wall -Werror sim/host.c -o build/check_host
build/check_host
m68k-linux-gnu-gcc -m68000 -Os -ffreestanding -fno-pie -Wall -Werror -c host/display.c -o build/display.o
m68k-linux-gnu-as -m68000 host/display.S -o build/shell.o
m68k-linux-gnu-ld -r build/display.o build/shell.o -o build/host-video.o
m68k-linux-gnu-nm -u build/host-video.o
