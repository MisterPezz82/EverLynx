# Credits and source notices

- **Pezz82** — EverLynx integration, testing and the EverBoy project that supplied the starting point for the launcher, cartridge interface and pixel branding.
- **Robert Peip** and [AtariLynx_MiSTer](https://github.com/MiSTer-devel/AtariLynx_MiSTer/tree/fa30cfcf67c2464f2ef83a88561a8b42f13f02d2) — Lynx FPGA core. The VHDL inputs and file list are pinned to that revision under upstream. See [upstream licence](upstream/LICENSE) and the [original project notice](https://github.com/MiSTer-devel/AtariLynx_MiSTer/blob/fa30cfcf67c2464f2ef83a88561a8b42f13f02d2/AtariLynx.sv). Local adaptations are applied by tools/prepare.py.
- **Krikzz** — Mega EverDrive Pro hardware, mapper examples and Mega-RV SPI interface. See [SPI licence](rtl/ed_spi.LICENSE).
- **EverBoy-derived code** — see the individual source headers and [GNU GPL version 3](COPYING.GPL3).
- **MAME**, **GHDL**, **Icarus Verilog** and **Verilator** — emulation and simulation tools used during development. The BIOS identifiers are documented by [MAME](https://github.com/mamedev/mame/blob/master/src/mame/atari/lynx.cpp) and [Libretro](https://docs.libretro.com/library/beetle_lynx/).

EverLynx is an independent project. Atari, Sega, Lynx, Mega Drive, Genesis, EverDrive and the featured games belong to their respective owners. No commercial game files or Lynx boot images are included.


The cartridge size table includes CRCs and lengths from [MAME’s Lynx software list](https://github.com/mamedev/mame/blob/master/hash/lynx.xml) under CC0-1.0, plus further payload checksums. No game data is needed to build the table.
