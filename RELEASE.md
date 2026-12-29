# EverLynx v0.2

Play Atari Lynx cartridges on your Mega Drive or Genesis with a **Mega EverDrive Pro**. The FPGA runs Robert Peip’s MiSTer Lynx core. Your console draws the picture with its own VDP.

**[Open the SD card builder](https://misterpezz82.github.io/EverLynx/EverLynx-Builder.html)** · [Installation guide and controls](https://github.com/MisterPezz82/EverLynx#get-playing)

![EverLynx](https://raw.githubusercontent.com/MisterPezz82/EverLynx/v0.2/docs/images/launch.png)

## Start here

1. Supply your own **512-byte Lynx BIOS** (usually `lynxboot.img`) and your own games. Neither is included. Unzip them first.
2. Use the online builder or download **EverLynx-Builder.html** below and open it in your browser. The source code downloads are for developers.
3. Choose the BIOS file and click **Download EverLynx ZIP**. The builder works locally. Keep the generated ZIP private because it contains your BIOS.
4. Extract the ZIP. Copy both `lnx` and `lyx` from its `MEGA/edapp` folder into `MEGA/edapp` on your working EverDrive Pro SD card. Keep other apps in place.
5. Put extracted games in a `Lynx` folder alongside `MEGA`. Safely eject, insert with the console off, then turn it on and select a game.

## What’s included

- One builder for headered and raw .lnx and .lyx games up to 512 KiB.
- EEPROM saves in compatible games and AUDIN banking for cartridges such as Alpine Games.
- Choose shared bezel and Turbo defaults in the builder. Save Settings overrides them per game.
- 510 payload checksums for direct loading, including different revisions.
- Auto rotation, a matching D-pad and per-game settings. Press Z or hold A alone on a three-button pad.
- Classic, Midnight and Off, plus optional CPU/GPU Turbo.

![RoadBlasters frame replay](https://raw.githubusercontent.com/MisterPezz82/EverLynx/v0.2/docs/images/classic.png)
![Settings menu](https://raw.githubusercontent.com/MisterPezz82/EverLynx/v0.2/docs/images/menu.png)

## Early release notes

Gauntlet, Blue Lightning, NFL Football, Ninja Gaiden III and Centipede passed console checks with the direct loader. MAME verified both portrait bezels. In simulation the Lynx CPU switched banks and recovered EEPROM data across resets in Normal and Turbo modes. The images above show a frame replay and a simulated menu.

Expect some bugs. Unrecognised files can still hit a file-size error or return to the menu. LynxSD, ComLynx and save states are unsupported. [Report an issue](https://github.com/MisterPezz82/EverLynx/issues/new/choose) with your console, OS, game revision and last visible message. Please leave out BIOS files, games and generated ZIPs.

Thanks to Robert Peip, the MiSTer community and Krikzz.
