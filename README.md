<p align="center"><img src="docs/images/loading.png" width="480" alt="EverLynx cartridge mascot and gold loading screen"></p>

# EverLynx

**Play Atari Lynx games on a Mega Drive or Genesis with a Mega EverDrive Pro.**

EverLynx runs Robert Peip’s MiSTer Lynx core on the FPGA inside the cartridge. The Mega Drive’s 68000 handles loading and controls, and its own video display processor draws the game and bezel. Select a game from the EverDrive menu and pick up your usual Mega Drive pad.

**[Build your SD card files online](https://misterpezz82.github.io/EverLynx/EverLynx-Builder.html)** · [Download the offline builder](https://github.com/MisterPezz82/EverLynx/releases/download/v0.2/EverLynx-Builder.html) · [Release notes](https://github.com/MisterPezz82/EverLynx/releases/tag/v0.2)

**You must supply your own Lynx BIOS and games.** Neither is included. The builder runs locally in your browser. The BIOS never leaves your device.

[Game notes](#game-notes) · [Dev diary](DIARY.md) · [Build from source](BUILD.md) · [Credits](CREDITS.md)

## Get playing

You need a working **Mega EverDrive Pro** with an SD card running an EverDrive OS that supports EDAPP, a Mega Drive or Genesis, and a three-button or six-button controller. These instructions assume your EverDrive already boots to its menu.

1. **Find your BIOS.** Use your own Atari Lynx boot ROM dump. The recommended file is `lynxboot.img` (also known as `lynxa.bin`), exactly **512 bytes**. Extract it from any archive first. The builder checks the contents. Renaming an unrelated file won’t work.
2. **[Open the builder](https://misterpezz82.github.io/EverLynx/EverLynx-Builder.html)** on your computer. Alternatively, download **EverLynx-Builder.html** from the release and open it in a modern browser. The GitHub source code ZIP is for developers.
3. **Choose the BIOS file** in the builder. Wait for **Standard BIOS recognised**, then click **Download EverLynx ZIP**. Extract `EverLynx-SD.zip` on your computer.
4. **Copy two folders.** Open the extracted `MEGA/edapp` folder. Copy both `lnx` and `lyx` into the existing `MEGA/edapp` folder on your SD card. Create `edapp` inside `MEGA` if missing. When upgrading, replace the EverLynx files and keep your other apps. Avoid creating `MEGA/MEGA`.
5. **Add your games.** Create a folder called `Lynx` alongside `MEGA`. Put your extracted `.lnx` and `.lyx` files there. No conversion or renaming is required.
6. **Play.** Safely eject the card, insert it with the console powered off, then power on. Open `Lynx` in the EverDrive menu and select a game. The BIOS is already inside the app. You only need to build once per release.

**Keep your generated ZIP and both app.md files private.** They contain your BIOS. Share the builder link instead.

```text
SD card
├── MEGA/edapp/
│   ├── lnx/   app.md   config.txt   mapper.rbf
│   └── lyx/   app.md   config.txt   mapper.rbf
└── Lynx/      your extracted games
```

## Controls

| Lynx function | Three-button pad | Six-button pad |
| --- | --- | --- |
| Move | D-pad | D-pad |
| A / B | B / C | B / C |
| Option 1 / Option 2 | A + Left / A + Right | X / Y |
| Pause | Start | Start |
| EverLynx menu | Hold A alone for 45 frames | Z |

Opening the menu pauses the core. Use Up and Down to pick a row and Left and Right to change it. Press **B on Save Settings** to remember your choices for that game. Press **Start** to resume.

<p align="center"><img src="docs/images/menu.png" width="480" alt="EverLynx settings showing Classic bezel, Auto orientation and turbo off"></p>

- **Bezel** offers Classic, Midnight and Off. Off keeps the native picture centred on black.
- **Orientation** defaults to Auto. The game database takes priority over header rotation. Unrecognised raw games default to landscape. Choose None, Clockwise or Anticlockwise to override Auto. The D-pad turns with the screen.
- **CPU/GPU Turbo** runs at about 1.33× the normal enable rate. Leave it off for the first test.

Landscape is 160 × 102 and portrait is 102 × 160. The earlier 2× option caused visible tearing and has been removed.

## Game saves and settings

Games with supported EEPROM save through their own menus or checkpoints. Keep the same filename and folder. **Save Settings** remembers menu choices for that game independently. Choose shared bezel and Turbo defaults in the builder. Existing per-game settings take priority.

EverLynx supports 93C46, 56, 66, 76 and 86 in 8-bit and 16-bit modes. The header or a known raw cartridge mapping selects the chip. Games without save support still play as originally designed. AUDIN banking works with complete dual sets, including Alpine Games. [Storage details](EEPROM-TEST.md)

## Game notes

| Game | Orientation | What we know |
| --- | --- | --- |
| Gauntlet: The Third Encounter | Clockwise | Passed on hardware, raw .lyx |
| Blue Lightning | Landscape | Passed on hardware, raw .lyx |
| NFL Football | Anticlockwise | Passed on hardware, headered .lnx |
| Ninja Gaiden III | Landscape | Passed on hardware, headered .lnx |
| Centipede | Anticlockwise | Prototype passed on hardware, headered .lnx |
| Double Dragon, Batman Returns | Landscape | Passed on the earlier direct-load test build |
| Klax | Clockwise | Correct rotation on hardware with the earlier direct loader |
| Rygar | Landscape | Played well on an earlier build |
| RoadBlasters | Landscape | Car, grass and HUD colours improved in replay.  |
| Lexis, Raiden | Anticlockwise | Rotation entries included.  |

Five games passed console checks with the direct loader. Simulation verified EEPROM writes, reads and recovery across resets in Normal and Turbo modes.

| Clockwise · Classic | Anticlockwise · Midnight |
| --- | --- |
| ![Clockwise shell](docs/images/cw.png) | ![Anticlockwise shell](docs/images/night.png) |

The rotating shells were checked in MAME with a solid test colour in the game window. Preparing the shell adds about 1.3 seconds the first time a portrait bezel is used.

| Classic | Bezel Off |
| --- | --- |
| ![RoadBlasters with the Lynx shell](docs/images/classic.png) | ![RoadBlasters centred on black](docs/images/off.png) |

The launcher and menu captures come from MAME with a simulated EverDrive interface. The RoadBlasters comparison replays a captured Lynx frame through the Mega Drive display code. [Read how the colour fix was tested](DIARY.md#why-the-grass-turned-black).

## Compatibility and troubleshooting

- The launcher recognises mixed-case extensions and detects a 64-byte LYNX header by its contents. Renamed headerless files are supported. The maximum payload is 512 KiB. Extract ZIPs first.
- **Game won’t open?** Check that both handler folders contain all three files shown above, that you selected an extracted game and that your OS supports EDAPP.
- **BIOS rejected?** The standard BIOS has SHA-1 `e4ed47fae31693e016b081c6bda48da5b70d7ccb`. The second recognised BIOS is experimental. Unknown images are rejected.
- **HEADER LOAD** uses the header for bank layout. **DIRECT LOAD** checks raw payloads against a table of 510 checksums. These are file revisions, not 510 tested games. Unknown checksums use the EverDrive file-size query, which can fail or return to the menu on hardware. If this happens, report the game, exact file size and last message. A file with extra data after a known image can match the shorter image.
- **VERSION** indicates an unexpected header version. **PADDED** means the loader rounded a raw image up in memory. Original files remain unchanged.
- LynxSD, ComLynx, BS93 RAM loading, save states, rewind and cheats are unsupported. Saving menu preferences is separate from game saves.
- Keep filenames and paths stable when updating. Back up existing game data first.

If you [report a problem](https://github.com/MisterPezz82/EverLynx/issues/new/choose), include the game revision, console model and region, EverDrive OS version, video connection, turbo setting and the last screen you saw. Please keep BIOS files, generated ZIPs and games out of bug reports.

Independent project by **Pezz82**. [Source acknowledgements and licence notices](CREDITS.md).
