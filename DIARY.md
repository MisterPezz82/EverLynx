# EverLynx dev diary

[Back to EverLynx](README.md)

## From a black screen to Batman Returns

The first two hardware tests gave us a black screen and no sound. Z did nothing. The launcher was supposed to draw text before the Lynx produced its first frame, so the first place to look was the Mega Drive startup code.

EverBoy already copied its launcher into work RAM and checked the copy before handing over to C. Bringing that approach across got us a solid blue screen. Blue was the backdrop just before the copy check, which narrowed the search without proving a memory fault.

We changed the order of the VDP setup, kept DMA off through the splash screen and postponed the shell upload until a nonblack game frame arrived. The next hardware report was the one we wanted. Batman Returns ran great, and Rygar played nicely too.

## Why the grass turned black

RoadBlasters gave us a very specific clue. Grass, the red car and parts of the HUD kept going black. The original converter accepted the first 15 nonblack colours in a frame. The sky gradient could use most of those slots before the car appeared.

The Mega Drive gives us four palette banks. We kept one for the bezel and split the other three between source lines 0–22, 23–78 and 79–101. When a region fills up, the converter now reuses a visible colour.

![RoadBlasters frame replay](docs/images/classic.png)

Across 69 affected MAME frames the old rule dropped 150,474 pixels to black. The revised FPGA simulation matched all 1,148,160 expected RGB333 samples, including the guard lines. The next test is to drive through a race on real hardware and watch the grass, car and HUD as the scenery changes.

## Why native resolution won

A native frame fits into two VBlank transfers. We can display one tile set while the other fills. Doubling both dimensions meant four times the data and eight transfers into one visible tile set. You could see the picture being updated in strips. We dropped that option and kept the native view with an optional bezel.

## Which way up?

A file called .lnx can be a raw image with a changed extension. EverLynx now examines the bytes, then calculates CRC32 during upload, excluding the header and padding. This lets the same game match whether it arrives raw or headered.

The table includes ten rotation entries and three cartridge layout exceptions. Klax turned clockwise on the console, with no manual adjustment.

## How Double Dragon helped us find the loader problem

Double Dragon returned to the EverDrive menu after the loading screen. Batman Returns showed FILE INFO ERROR. The same mapper ran Double Dragon, Batman and Klax when we skipped the EverDrive file-size request. That narrowed the problem to the query or its timing.

The FPGA already calculates CRC32 during transfer. Now the launcher compares that running result at known payload lengths. A matching checksum avoids the request. A header supplies the bank layout when present. The 509 entries include multiple revisions and two short raw images. Files outside that list can still hit the original issue.

Gauntlet, Blue Lightning, NFL Football, Ninja Gaiden III and Centipede then passed a mixed hardware test, switching between landscape and both portrait orientations.

## Turning the handheld

![Clockwise shell](docs/images/cw.png) ![Anticlockwise shell](docs/images/ccw.png)

The 102 × 160 game window leaves 32 lines above and below it. The first implementation took more than a second to draw the grips after the core had started. We moved the work to loading or pause and reused one set of 384 tiles for both directions. The D-pad sits above the picture clockwise and below it anticlockwise.

MAME showed a completed frame every two vertical blanks in all five display checks. The previews use a flat test colour.

## v0.2 | Cartridge saves and bank switching

The builder writes shared defaults into both file handlers. Per-game settings keep their original storage location. EEPROM data lives in a separate part of the same battery RAM allocation. The direct loader recognises 510 payloads.

The board simulation exercised five serial memory sizes in both word widths. Synthetic Lynx CPU programs checked bank selection and EEPROM recovery after reset with Turbo on and off. The FPGA build uses 12,123 of 15,408 logic elements.
