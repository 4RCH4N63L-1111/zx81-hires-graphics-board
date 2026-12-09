# ZX81 Hi-Res Graphics Board (v3)

A KiCad 7 re-creation of the **G007 Hi-Res Graphics Pack** for the Sinclair ZX81. The board gives the ZX81 a **256 × 192 pixel** bitmapped display and extends ZX81 BASIC with commands for lines, points, filled triangles and text at any pixel position. All of this comes from a 2K EPROM.

The board plugs into the ZX81's rear expansion edge connector, and a RAM pack plugs into the through port on the far end.

> **Status: untested design.** Revision 3 fixes the v2 build, where the ZX81 and RAM-pack ports were wired the wrong way round. Revision 3.1 brings the schematic into line with the PCB and passes KiCad 10 ERC and DRC with no violations. Check the board against your own hardware before ordering. See [Known issues](#known-issues).

![PCB, top (KiCad 3D render)](docs/images/pcb_3d_top.png)

## Contents

| Path | What it is |
|---|---|
| `ZX81 Hi-Res Graphics Board (v3).kicad_pro` / `.kicad_sch` / `.kicad_pcb` | KiCad project: schematic and PCB |
| `G007HiRes.kicad_sym`, `G007HiRes.pretty/` | Project-local symbol and footprint libraries |
| `fabrication/zx81-hires-v3-gerbers.zip` | Gerbers and drill file, ready to upload to a PCB maker |
| `fabrication/gerbers/` | The same files, unzipped |
| `fabrication/bom.csv` | Bill of materials |
| `docs/schematic.pdf`, `docs/images/schematic.svg` | Schematic, printable and as a vector image |
| `docs/design-notes.txt` | Revision history and design assumptions (v1–v3) |
| `enclosure/*.stl` | 3D-printable enclosure: base and lid |
| `enclosure/zx81_hires_enclosure.scad` | OpenSCAD source for the enclosure (editable) |

## The board

| | |
|---|---|
| Size | 134.3 × 117.9 mm overall, with a stepped outline. A 59.6 mm finger tab sits at each end. |
| Layers | 2. All parts are through-hole. |
| J2 (top tab, straight edge) | **ZX81 end.** Fit a 23-way socket here; the ZX81's edge connector plugs into it. Carries /ROMCS and /RAMCS. |
| J1 (bottom tab, keyed) | **Keyed end: plugs into the RAM pack.** Edge fingers with the key slot at position 3. /ROMCS and /RAMCS are not connected here. |
| Logic | U101 74HCT126, U102 74HC04, U103 74HC125, U104 74HC11, U105 74HC00, U106 74LS02, U107 74HC27, U108 74LS260, U109 74HC74, U110 74HC374 |
| ROM | U11, a 2716 (2K) EPROM holding the G007 firmware |
| Passives | R1 1k; C1–C3 100n decoupling |
| Design rules | 0.2 mm clearance, 0.25 mm minimum track width, 0.8/0.4 mm vias |

### Schematic

![Schematic](docs/images/schematic.png)

[Schematic as PDF](docs/schematic.pdf)

### PCB

| Top | Bottom |
|---|---|
| ![PCB top](docs/images/pcb_3d_top.png) | ![PCB bottom](docs/images/pcb_3d_bottom.png) |

The tracks are autorouted, so the layout is electrically equivalent to the original board but does not look like it. The outline and part placement were scaled from a photograph of an original board. Dimensions are good to about ±1 mm, so measure your board before you order.

### Revision 3 changes

The v2 board was built and tested, and the two ports turned out to be the wrong way round. v3 re-routes only six nets: `/D6`, `/D7`, `D6'`, `D7'`, `/ROM_CS` and `/RAM_CS`.

| Side | Connections |
|---|---|
| ZX81 side (J2) | /ROM_CS → U105 pin 3; /RAM_CS → U105 pin 11; D7 → U11 pin 17; D6 → U11 pin 16 |
| RAM side (J1) | D7′ → U110 pin 18; D6′ → U110 pin 17. /ROM_CS and /RAM_CS are not connected (pads A2 and B23 are left open). |

![v3 re-routed nets highlighted](docs/images/v3_rerouted_nets.png)

### Revision 3.1 (KiCad check fixes)

- **Schematic:** J2 A2 and B23 are now wired to /RAM_CS and /ROM_CS, matching the PCB. J1 A2 and B23 are marked as no-connects. Off-grid parts were snapped to the grid.
- **PCB nets:** net names were updated to match the schematic, and unused pins got their own no-connect nets. Copper is unchanged.
- **Silkscreen:**
  - J1 now reads "KEYED END: PLUGS INTO RAM PACK" and J2 reads "ZX81 END: ZX81 PLUGS IN HERE (FIT SOCKET)".
  - The C1–C3 and R1 outlines no longer cover pads.
  - The title text and C3 label were moved clear of other parts.
- **Rules:**
  - Copper-to-edge clearance is 0.3 mm.
  - A custom rule (`.kicad_dru`) lets the J1 and J2 edge fingers run to the board edge.
- **KiCad 10.0.8 results:** ERC 0 violations; DRC 0 violations, 0 unconnected items, 0 schematic-parity issues.

You can rework an existing v2 board as follows:
1. Cut the tracks to D6 and D7 (A7, A1) at J1 and J2.
2. Cut ROM_CS (B23) and RAM_CS (A2) at J1.
3. Wire the connections shown in the table above.

### Building one

1. **PCB:** upload `fabrication/zx81-hires-v3-gerbers.zip` to any PCB maker (2-layer, 1.6 mm, 0.4 mm minimum drill). Ask for **bevelled edge fingers** if offered, because the RAM pack plugs onto J1.
2. **Parts:** see `fabrication/bom.csv`. Use sockets for all the ICs.
3. **EPROM:** program a 2716 with the G007 ROM image. The image is not in this repo. EightyOne users already have it as `g007hrg.rom`, and the [Hackaday G007 project](https://hackaday.io/project/31458-zx81-hi-res-graphics-board-g007) has more information. A modern builder has documented a [4K (2732) upgrade](https://hackaday.io/project/31458/log/222962-upgrading-to-4k-eprom), but the original uses a 2716.
4. **Memory:** you need a RAM pack, 16K recommended. The hi-res display file takes about 6.4K.

## Enclosure

![Enclosure assembly](docs/images/enclosure_assembly.png)

| Base | Lid (underside) |
|---|---|
| ![Base](docs/images/enclosure_base.png) | ![Lid](docs/images/enclosure_lid.png) |

The PCB has no mounting holes, so the enclosure clamps the board by its edge:

- **Base** (`enclosure/zx81_hires_enclosure_base.stl`): a shallow tray. The PCB rests on its 2 mm walls, with 4 mm of space underneath for component leads. Two low ribs stop the board flexing.
- **Lid** (`enclosure/zx81_hires_enclosure_lid.stl`): inner walls press down on the same 2 mm rim of the board. The outer skirt slides over the PCB edge and the base as a friction fit. There is 14 mm of headroom for socketed ICs, vent slots over the logic, and engraved labels marking the J2 (ZX81) and J1 (to RAM pack) ends.
- Both finger tabs pass through notches in the skirt and stay fully exposed.

Print both parts flat, with the lid roof down. No supports are needed, and PLA or PETG at 0.2 mm layers works. The outline came from a photo, so **check `body_w`, `body_h` and `over` in the `.scad` against your board** and re-export if needed:

```sh
openscad -D 'part="base"' -o zx81_hires_enclosure_base.stl enclosure/zx81_hires_enclosure.scad
openscad -D 'part="lid"'  -o zx81_hires_enclosure_lid.stl  enclosure/zx81_hires_enclosure.scad
```

If you fit the original-style 23-way socket on J2, it sits on the exposed tab outside the case.

## Compatible software

Very little software was ever written for the G007. I found no 1980s commercial game that requires it. Here is what exists:

| Title | Type | Notes |
|---|---|---|
| G007 manual example programs 1–5 | BASIC listings | Circles, a user-defined-character figure, a Moiré pattern and two 3D surface plots. Appendix C of the [original manual](https://cdn.hackaday.io/files/314581345899072/G007%20Hi-Res%20Graphics%20Pack%20(Nottingdale%20Technology%20Centre).txt). EightyOne 1.38 and later also ships them. |
| Maplin Magazine programs 1–5 | Magazine type-ins | From [Maplin Magazine, Dec 1983](https://www.worldradiohistory.com/UK/Mapelin/Maplin%20Electronics%201983-12.pdf), "Extra High Resolution Graphics for the ZX81" |
| **Thro' The Wall** (2014) | Game (Breakout) | A z88dk-built game released with separate builds for lo-res, WRX, Memotech HRG and **G007**. It was announced on the [sinclairzxworld "New ZX81 Games" thread](https://www.sinclairzxworld.com/viewtopic.php?p=15530). Suggested setup: 16K RAM pack, HRG board set to G007. |
| z88dk examples: `dstar.c`, `microman.c`, `globe.c`, `hawk.c`, `snakes.c` | C source, build it yourself | Build with `zcc +zx81 -clib=g007 -create-app …` ([z88dk](https://github.com/z88dk/z88dk)). Before running, type `CLS 2` and `SLOW 4` in BASIC (`microman.c` needs `CLS 4`). |

**Software for other hi-res methods will not work on this board.** WRX, pseudo hi-res, Quicksilva QS Character Board, CHR$128/UDG boards and Memotech HRG games each need their own hardware or technique. The G007 has its own ROM, BASIC syntax and display-file layout, so software is not interchangeable in either direction.

**Emulation:** [EightyOne](https://github.com/charlierobson/EightyOne/releases) supports the G007. Select the G007 hi-res option in Hardware, with the 16K RAM pack. Version 1.38 and later maps the internal 1K RAM automatically.

## Programming the hi-res display

Everything below comes from the original G007 manual and the Maplin article. The manual's G007 variable addresses were cross-checked against a disassembly of the ROM.

### Basics

- The screen is **256 × 192 pixels**. **(0,0) is the bottom left** and y increases upward.
- In hi-res mode, one lo-res text line at the bottom shows reports and INPUT.
- The display file (about 6.4K) is created automatically by the first hi-res command. It is kept in a special BASIC line that shows in LIST as `G007`, and that line cannot be edited.
- **Enter and LIST programs in lo-res.** You cannot LIST in hi-res.
- RUN does not clear the hi-res screen. Start programs with `CLS 1` or `CLS 2`.

### BASIC extensions

The G007 adds a number after `SLOW`, `FAST`, `CLS`, `COPY` and `PLOT`. Without the number, the commands behave as on a standard ZX81 (except PLOT).

**`SLOW n` / `FAST n`** switch display mode. n = 0 or no number gives lo-res. n = 1–6 gives hi-res and also sets how PRINT works:

| n | PRINT mode |
|---|---|
| 1 | Normal printing, inverse video |
| 2 | Normal printing |
| 3 | At the PLOT position, foreground white |
| 4 | At the PLOT position, foreground black |
| 5 | At the PLOT position, background inverted |
| 6 | At the PLOT position, foreground inverted |

**`CLS n`** clears or inverts a screen:

| n | Effect |
|---|---|
| 0 | Clear lo-res |
| 1 | Clear hi-res to black |
| 2 | Clear hi-res to white |
| 3 | Invert hi-res |

CLS 1 and CLS 2 also reset the PLOT position to 0,0.

**`COPY n`** sends a screen to the ZX Printer: COPY 0 for lo-res, COPY 1 for hi-res.

**`PLOT n,x,y`** is the main drawing command:

| n | Action |
|---|---|
| 1 / 2 / 3 / 4 | Line from the previous position: white / black / invert / invert without the last point |
| 5–8 | As 1–4, with x,y relative to the previous position |
| +32 / +64 / +96 | Add to a line code (1–8) for coarse dotted / fine dotted / chain-dotted lines |
| 9 / 10 / 11 | Single point: white / black / invert |
| 12 | Move only (sets the position, draws nothing) |
| 13–16 | As 9–12, relative |
| 41 / 42 / 43 / 44 | Filled triangle (this point and the previous two): white / black / invert / invert without the last edge |
| 45–48 | As 41–44, relative |
| 73–80 | Textured triangle fill |
| +16 on a triangle code | Keep the earlier vertex fixed, for fans, filled circles and pie charts |
| 130 | Move the graphics origin to x,y |
| −1 / 0 | Original ZX81 lo-res PLOT / UNPLOT |

**Other features:**

- **Fill texture:** POKE 8970 and 8971:

  | POKE values | Texture |
  |---|---|
  | 85,0 | Grey (the default) |
  | 0,17 | Left diagonal |
  | 17,0 | Right diagonal |
  | 17,17 | Cross-hatch |
  | 0,1 | Fine dots |

- **Line patterns:** the four broken-line patterns are stored at 9012–9015 and can be changed with POKE.
- **Read a pixel:** `PLOT 12,x,y` then `PEEK 8983`. A non-zero result means the pixel is black.
- **Text:** PRINT works in hi-res, but only with strings, so use `STR$` for numbers. `AT`, `TAB` and `SCROLL` are not supported. In modes 3–6 the text's top-left corner goes at the PLOT position.
- **User-defined characters:** you can redefine CHR$ 160–191. Use 8 bytes each from address `8448+8*(K-160)`, top row first, most significant bit on the left.
- **Saving a picture with its program:** in FAST mode, `RAND USR 764`. Load it with `LOAD ""` after setting up a hi-res screen, e.g. with `CLS 2`. An ordinary SAVE discards the display file.
- **Free the display memory:** `RAND USR 11737`.

### Example: outline circle, filled pie, and text

```basic
10 SLOW 4
20 CLS 2
30 REM OUTLINE CIRCLE, BLACK LINES
40 PLOT 12,188,96
50 FOR A=0 TO 2*PI+.01 STEP PI/18
60 PLOT 2,128+60*COS A,96+60*SIN A
70 NEXT A
80 REM FILLED PIE: CENTRE, FIRST RIM POINT, THEN FIXED-VERTEX TRIANGLES (42+16)
90 PLOT 12,128,96
100 PLOT 12,158,96
110 FOR A=PI/18 TO PI/2+.01 STEP PI/18
120 PLOT 58,128+30*COS A,96+30*SIN A
130 NEXT A
140 REM TEXT AT THE PLOT POSITION (SLOW 4 = BLACK TEXT)
150 PLOT 12,8,186
160 PRINT "ZX81 HI-RES"
```

### Machine code

| What | How |
|---|---|
| Hi-res on / off | No ROM call is needed: load the Z80 `I` register with `$1F` (hi-res) or `$1E` (lo-res). Make sure the display file exists first (call 11807 / `$2E1F`, or use any hi-res BASIC command). |
| PLOT | `CALL 10566` (`$2946`) with A = PLOT number, BC = x, DE = y (signed 16-bit) |
| Set up the display file | `CALL 11807` (`$2E1F`) |
| CLS | `CALL 11858` (`$2E52`) with A = n |
| Delete the display file | `CALL 11737` (`$2DD9`). This leaves the machine in FAST mode: `CALL 519` afterwards. |

**Memory map:**
- The G007 ROM sits at `$2800–$2FFF`.
- The ZX81's internal 1K RAM moves to `$2000–$27FF`, where it holds the G007 variables and character table.
- Two areas survive NEW and can be used for your own code or data: 8448–8703, and 9018–9117 (which is cleared when the G007 variables are initialised).

**Display file layout:**
- Each pixel row is 34 bytes: 32 visible plus 2 blank. The leftmost pixel is the most significant bit.
- The 192 rows run top to bottom, 6528 bytes in all.
- A set bit is black (CLS 2 fills with zeros).
- The display file sits at the end of the BASIC program, so **it moves whenever BASIC lines change**. Always read its start address from `(8968)` (`$2308`).

```text
address = PEEK16(8968) + 34*row + INT(x/8)        ; row 0 = top  (row = 191 - y)
mask    = $80 >> (x AND 7)
```

A minimal Z80 routine that sets a pixel without going through the ROM:

```asm
; Set pixel black.  In: B = x (0-255), C = row from top (0-191)
; Corrupts AF, BC, DE, HL.
PIXEL:  ld   l,c
        ld   h,0
        add  hl,hl          ; row*2
        ld   d,h
        ld   e,l
        add  hl,hl          ; row*4
        add  hl,hl          ; row*8
        add  hl,hl          ; row*16
        add  hl,hl          ; row*32
        add  hl,de          ; row*34
        ld   de,(8968)      ; hi-res display file start ($2308)
        add  hl,de
        ld   a,b
        rrca
        rrca
        rrca
        and  $1F            ; x / 8
        ld   e,a
        ld   d,0
        add  hl,de          ; byte address
        ld   a,b
        and  7              ; bit number within the byte
        ld   b,a
        ld   a,$80
        jr   z,SET
SHIFT:  srl  a
        djnz SHIFT
SET:    or   (hl)
        ld   (hl),a
        ret
```

For C, [z88dk](https://github.com/z88dk/z88dk) has a G007 graphics library (`-clib=g007`, or `-clib=g007ansi` for text as well). It supports the usual `plot()`, `draw()`, `circle()` and sprite calls.

## Known issues

- The design has not been built and tested in its v3/v3.1 form.
- The board outline was scaled from a photograph and is good to about ±1 mm.
- Some inputs are assumed to be tied to 0 V and need checking against an original board: U101 pins 9/12, U103 pins 9/12 and U108 pin 8.
- The design notes call U110 a 74LS374 in one place. The schematic and BOM use a 74HC374.
- The files are in KiCad 7 format. Opening and saving them in KiCad 8 or later upgrades the file format.

## Credits

- **Gary Keall**: circuit design of the original G007 Hi-Res Graphics Pack.
- **Nottingdale Technology Centre Ltd**, London: made and sold the original G007, with its ROM and manual (1983).
- **Maplin Electronics**: published the design as a build-it-yourself kit (LK23A) in *Maplin Magazine*, December 1983.
- **Dicky**: spotted the problems with the v2 board that led to the revision 3 fixes.
- The [ZX81 hi-res graphics board G007](https://hackaday.io/project/31458-zx81-hi-res-graphics-board-g007) Hackaday project: kept the manual, the Maplin parts list and the ROM disassembly available.
- [z88dk](https://github.com/z88dk/z88dk) and [EightyOne](https://github.com/charlierobson/EightyOne): G007 library and emulation.

The G007 ROM, manual and Maplin article remain the property of their original rights holders. They are referenced here, not redistributed.
