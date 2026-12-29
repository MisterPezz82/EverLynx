set -eu
cd "$(dirname "$0")/.."
bash tools/host.sh
m68k-linux-gnu-as -m68000 host/start.S -o build/start.o
m68k-linux-gnu-gcc -m68000 -Os -ffreestanding -fno-pie -Wall -Werror -c host/launch.c -o build/launch.o
m68k-linux-gnu-ld -T host/launch.ld build/start.o build/launch.o build/host-video.o -o build/launcher.elf
m68k-linux-gnu-objcopy -O binary build/launcher.elf build/launcher.bin
