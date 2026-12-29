# EverLynx v0.2 game saves

## Settings and storage

The builder puts shared bezel and Turbo defaults in both applications at 0x1e8. Use Save Settings in the menu to override them for the current game. The v0.1 settings format at BRM word zero is unchanged. Rebuild both apps to change the defaults. There is no extra options.dat query during startup.

The standard EDAPP BRM_SIZE=1 allocation provides 8192 bytes per game. Each EEPROM byte is stored in a tagged word at 2048 through 4095. This makes both blank zero-filled and FF-filled images read as erased. The game controls saves through its own commands. Save Settings is independent. Raw emulator EEPROM files cannot be copied into this tagged layout.

Header byte 60 selects 93C46/56/66/76/86, with bit 7 for 8-bit words. LynxSD files and unsupported flags are outside this build. A raw game needs an explicit EEPROM mapping. Alpine Games has mappings for 95A1EA09 and 6BE0E860. These select 93C46 and two 256 KiB halves for a 512 KiB raw payload. Ordinary games with no battery storage cannot save progress through this feature.

## AUDIN banking

When a header sets bit 0 of byte 59 and the ROM contains two complete bank sets, Mikey IODAT bit 4 selects the second set. The offset is the combined capacity of the two RCART banks. Changing this bit invalidates prefetched data. The EEPROM return signal does not select ROM banks. A single set with the flag still set shows NO AUDIN and cannot read beyond that set. The overall payload limit remains 512 KiB.

The local MAME list has one flagged title in 119 entries, Alpine Games. Two checksums in the EverLynx game table refer to the same title. The catalogue is not a count of every homebrew title.

## Test on hardware

1. Launch Alpine Games on a spare test path. Try several events and watch for bad graphics, stalls or resets. Check that the menu shows neither NO AUDIN nor NO EEPROM. Keep the name and path unchanged between runs.
2. Save progress or a high score via the game. Change the bezel and use Save Settings. Let the game finish saving and return to the EverDrive menu.
3. Launch a different title, then relaunch the first game. Confirm both the in-game save and bezel. Repeat after a power cycle.
4. Change just the bezel and verify that the game save survives. Repeat with Turbo on and check that a second title does not share the data.

## Reproduce the bench tests

Run bash tools/check.sh followed by bash tools/save_cpu.sh in WSL with GHDL and Verilator. The board test exercises all ten modes. The CPU test runs synthetic firmware through the synthesised Lynx core, cartridge pins and serial memory model for 93C46 x16 with normal and Turbo timing. It checks the lower, upper and lower read sequence on both RCART ports, as well as a control with switching disabled. The testbench retains battery RAM on reset. It does not model SD file management by the EverDrive firmware.

Reference material includes the [header flag specification](https://atarigamer.github.io/lynxcc/lnx.html) and [EDAPP backup memory sizing](https://github.com/krikzz/mega-ed-pub/blob/master/edapp/README.md).
