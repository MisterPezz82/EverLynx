# Building EverLynx

Run from the repository root on Linux or WSL. The Lynx VHDL used in this build is included under upstream. Keep that tree unchanged. The preparation script writes adapted files to build/rtl.

## Tools

Use Python 3, GCC, GHDL with VHDL 2008 support, Icarus Verilog, the m68k-linux-gnu GCC and binutils toolchain, and Quartus II 13.1 for Cyclone IV E. Put quartus_sh on PATH. The board script also supports the original proot environment through QUARTUS_SANDBOX. The checked-in shell assets avoid needing Windows fonts for a normal build.

## Build without a BIOS

```sh
bash tools/check.sh
bash tools/save_cpu.sh  # requires Verilator
bash tools/link.sh
bash tools/board.sh
python3 tools/builder.py
```

Check build/board.log and the fit and timing summaries in build/board. The target is the EP4CE15F23C8. The current build uses 12,123 of 15,408 logic elements with +2.667 ns worst constrained setup and +0.162 ns hold slack. External bus timing and actual firmware behaviour still need hardware verification.

The output is build/EverLynx-Builder.html. The page embeds an empty BIOS slot, launcher, mapper and configuration for both extensions. Copy a verified builder to docs/EverLynx-Builder.html to refresh the static site.

## Local integration test

With your own standard 512-byte BIOS, Node 22 and MAME installed, run the following after the build.

```sh
bash tools/private.sh /path/to/lynxboot.img
node sim/builder.cjs /path/to/lynxboot.img
bash tools/loader.sh
bash tools/portrait.sh
```

The ZIP comparison checks all six files against the private build. MAME uses synthetic data and scripted path, size and CRC responses. The board test independently checks the hardware CRC arithmetic. Neither test proves the firmware path query on physical hardware.

Keep build/ private. Even a launcher called app.md is a binary with a copy of the BIOS. Never attach generated user ZIPs or personal game files to a release.
