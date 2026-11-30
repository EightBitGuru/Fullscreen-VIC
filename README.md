# <div><div>Full Screen Text and Full Screen Bitmap</div><div>Copyright © 2026 [8-Bit Guru](mailto:the8bitguru@gmail.com)</div></div>

Two programs for the Commodore VIC-20 whose display covers the whole picture, borders included, on PAL and NTSC. Both are on **FULLSCRN.d64**:

* **FST (Full Screen Text)** shows a page of text with a separate colour for every character, and **runs unexpanded**.
* **FSB (Full Screen Bitmap)** plots pixels anywhere on the screen, in 8 x 16 cells, and needs an **8K expansion or more**.

**NOTE:** both have been checked only in VICE 3.10, not on a real VIC-20. The sizes are what fits the VICE window with *full* borders. Its normal view shows less around the edges, and a television may too. On PAL, the last row of cells is cut off by the end of the frame, and VICE leaves the last raster line of the frame black. On NTSC, VICE draws the window a raster line low at its horizontal origin of 0, which leaves one black line above it and one below.

Neither program needs anything to be timed to the cycle. They share a plain **frame timer**: VIA #2 timer 1, which runs from the same clock as the VIC. Its period is a frame, or half a frame for FST on PAL, and it is started as raster line 0 begins, so each interrupt stays at the same place on the screen.

## License

Creation of modified or derivative works using, in whole or in part, any sourcecode, assets, or binary artifact originating from this project is subject to the following:

* **Free for non-commercial use** (you must clearly include a credit link to this project within your project).

* **Commercial use is expressly forbidden** except by explicit consent from the copyright holder.

## Quickstart

**FULLSCRN.d64** holds both programs, already built. In VICE, set full borders to see the whole screen (use `vic20ntsc` for NTSC):

    xvic.exe -model vic20pal -memory none -VICborders 1 -autostart FULLSCRN.d64:fst
    xvic.exe -model vic20pal -memory 8k   -VICborders 1 -autostart FULLSCRN.d64:fsb

Keep `-model` before `-memory`: choosing the model resets the machine to unexpanded, and FSB then drops to `READY.`

On a VIC-20, `LOAD "FST",8` or `LOAD "FSB",8`, then `RUN`. PAL or NTSC is detected at run time. Reset the machine to leave either program.

## Full Screen Text

| | PAL | NTSC |
|---|---:|---:|
| Columns x rows (the standard screen is 22 x 23) | 32 x 37 | 29 x 32 |
| Characters, each with its own colour | 1,184 | 928 |
| CPU time left for your program | about 80% | about 99% |

The demo is a page about the VIC-20, in the upper and lower case ROM characters. It is stored once and word-wrapped when the program starts, to fit the width of the screen, with a few sentences that only one video standard shows. It runs on every memory configuration: a loader moves it to where an unexpanded VIC-20 would have it.

**How it works.** The VIC shows one large window, with all of its characters in memory at `$1800`. NTSC's 928 cells fit the 1,024 of colour memory, so nothing happens during the frame. PAL's 1,184 are 160 more, so the bottom five rows (32-36) share colour memory with the top five (0-4). Both sets of colours are kept in RAM and swapped twice a frame, at raster lines 0 and 156, by the frame timer's two interrupts. Each swap has more than ten raster lines to spare.

**Writing to the screen.** Characters are screen codes (0-255) and colours are 0-7; the background and border are black. `VIDEOFLG` (`$04`) is 0 on PAL and 1 on NTSC.

| To change | PAL | NTSC |
|---|---|---|
| A character | `$1800 + 32 * row + column` | `$1800 + 29 * row + column` |
| A colour, rows 5-31 | `$9400 + 32 * row + column` | `$9400 + 29 * row + column` (every row) |
| A colour, rows 0-4 | `$1CA0 + 32 * row + column` (`Top_Hues`) | |
| A colour, rows 32-36 | `$1D40 + 32 * (row - 32) + column` (`Bottom_Hues`) | |

On PAL do not write to colour memory at `$9400-$949F`, which the swaps overwrite. A change to either buffer shows within two frames. The KERNAL's screen output (`CHROUT`) does not work.

**Memory.** The program is loaded at `$1001-$1764`, with 155 bytes to spare below the screen at `$1800-$1C9F`. `Top_Hues` and `Bottom_Hues` are at `$1CA0-$1DDF`, which leaves `$1DE0-$1FFF` (544 bytes) free. To make room for your own program, replace the page: its text (`FST_page_text.asm`, 1,000 bytes) and the renderer (`FST_page_renderer.asm`, about 320 bytes).

## Full Screen Bitmap

| | PAL | NTSC |
|---|---:|---:|
| Pixels that can be plotted | 256 x 304, of which 293 rows show | 232 x 256 |
| Cells (8 x 16 pixels), each with one colour | 32 x 19 | 29 x 16 |
| Patterns for cells with pixels in them | 217 | 226 |
| CPU time left over, with a still picture | about 99% | about 99% |

**The demo** has a frame around the very edge of the screen with colours running around it, a message scrolling across the whole width, and a wireframe cube, octahedron and pyramid spinning in turn, at about 14 pictures a second on PAL and 13 on NTSC.

**The limit.** The VIC can only read the 4K of RAM at `$1000`, which holds 256 patterns of 16 bytes, and the screen takes some of them. So not every cell can have a pattern of its own. The limit is on *different* patterns, not on cells: any number of cells can show the same one, which is how the demo's frame covers 96 PAL cells with 8 patterns. A raster split does not raise the limit, because there is no more RAM that the VIC can read for it to switch to.

`plot_pixel` handles this for pictures that are mostly empty. Every cell starts by showing one blank pattern, and gets one of its own the first time a pixel is plotted in it. Pixels can be anywhere on the screen until the patterns run out: 217 cells is a little over a third of the PAL picture, and 226 a little under half of the NTSC one. Thin shapes spread over many cells; solid areas use them up sooner.

Nothing in the display has to happen at a particular time in the frame on either standard: every cell has its own colour memory.

**Routines.**

| Routine | Does | Set first |
|---|---|---|
| `FSB_graphics.plot_pixel` | Sets a pixel and its cell's colour. Returns Carry set if it did not: the pixel is off the screen, or there is no pattern left for its cell | `PLOTX`, `PLOTYL/H`, `PENHUE` |
| `FSB_graphics.clear_bitmap` | Clears the screen and frees every pattern | |
| `FSB_graphics.reserve_codes` | Sets aside a run of patterns for shared tiles or cells that you draw yourself | `.A` (how many) |
| `FSB_lettering.draw_letter` | Draws a ROM character at any pixel position, at single or double size | `.A` (screen code), `LETX`, `LETYL/H`, `LETSCALE`, `PENHUE` |
| `FSB_lettering.draw_string` | Draws a string ending with `$FF` | `STRPTRL/H` and as above |
| `FSB_window.window_open` | Sets up a double-buffered drawing window of 20 x 10 cells (160 x 160 pixels), which takes two lots of 80 patterns | `.X`, `.Y` (its cell), `.A` (`$9004` just below it) |
| `FSB_window.window_begin` | Starts a blank picture, out of sight | |
| `FSB_window.window_line` | Draws a line in it, much faster than plotting its pixels one at a time | `LINEX0`, `LINEY0`, `LINEX1`, `LINEY1` |
| `FSB_window.window_flip` | Swaps the picture in while the VIC is below the window, so that it does not tear | |
| `FSB_window.window_colour` | Colours the whole window | `.A` |
| `FSB_scroller.scroll_open`, `scroll_step` | A message that moves a pixel at a time across the whole width, in patterns whose codes are fixed (`PAL_SCROLL_CODE`, `NTSC_SCROLL_CODE`) | `.A/.X` (text) |

The labels are in `FSB_runtime_memory.asm`. `FRAMECNT` counts frames. A routine whose address you put in `Frame_Hook` is called from the IRQ at the top of every frame; the demo moves its scroller and frame colours from there. There is no routine to unset a pixel, and outside the window a cell keeps its pattern until `clear_bitmap`. `draw_letter` plots a pixel at a time, which is simple but not fast. A window picture that needs more than 80 cells loses the pixels of the extra ones (the demo's pictures use at most 65).

In the demo the scroller and the frame colours take up to a third of a PAL frame and two fifths of an NTSC one in the frames where the colours move, every fourth. The colours change while the screen is being drawn, so for one frame a cell of the frame can show two colours.

**Memory.** `$1000-$1FFF` is the screen and the patterns. The program and its demo are at `$2000-$3C7F`, which leaves 640 bytes of the first 8K of expansion free below the window's buffers at `$3F00-$3FDF`. Replacing the demo frees about 4.5K. Other expansion blocks are yours.

## Your program

Replace `main_loop` in `FST_main_program.asm`, or `main_loop` and the drawing in `FSB_demo.asm`. It starts once the display is set up.

* Leave VIA #2 timer 1, its interrupt enable and the IRQ vector at `$0314` alone.
* In FST, do not disable interrupts for more than about 10 raster lines (700 cycles), or a PAL colour swap may be too late.
* Leave `VIDEOFLG` (`$04`) alone. FST uses `$05-$06` and `$0B-$16` only while it draws its page, and its loader uses `$FB-$FE` before the program starts. FSB's routines use `$05-$06`, `$0B-$3E`, `$50-$60` (the scroller), `$0200-$0227` and, with a window, `$3F00-$3FDF`. Its demo also uses `$40-$4D` and `$62-$7C`.
* A routine in FSB's `Frame_Hook` runs in the IRQ: it must not use zero page that the main program uses.
* The KERNAL's IRQ no longer runs, so there is no keyboard scan, jiffy clock or cursor, and the RESTORE key is switched off.

## Build / Run

**You need [KickAssembler 5.25](https://theweb.dk/KickAssembler/Main.html#frontpage)**, Java to run it, and Python for the build script and tests.

    python build.py         builds fst.prg, fsb.prg (with .vs symbol files) and FULLSCRN.d64

Set the `KICKASS` environment variable if `KickAss.jar` is not where `build.py` looks. The build runs `fst.asm`, `fsb.asm` and then `fullscrn.asm`, which puts the two programs on the disk. It stops with a message if a program does not fit, or if a layout that the timing relies on has moved.

| Files | Hold |
|---|---|
| `FST_frame_timer.asm`, `FST_runtime_constants.asm`, `FST_runtime_memory.asm` | The frame timer and what both programs share. Each root file gives the timer its three hooks and its periods (`FST_hooks`) |
| `fst.asm` and the other `FST_` files | Full Screen Text |
| `fsb.asm` and the `FSB_` files | Full Screen Bitmap |

The tests drive `xvic` from Python. Run them from `tests/` with `python -I`; their tool paths are at the top of `vice_tool.py` and `vice_run.py`. They compare `xvic` screenshots, which are of whole raster lines and so reach further right than the window does. `screen_check.py` therefore holds the part that the window shows (`VISIBLE`), measured from the window itself, and both display tests require the display to fill it.

| Script | Checks |
|---|---|
| `screen_check.py` | FST pixel by pixel: its page against a word wrap done by the test, then random characters and colours; the time to spare in the PAL colour swaps; CPU time. `autostart` checks it from the disk, unexpanded and with 3K to 24K. `control` checks that each PAL swap is needed by its rows and no others |
| `bitmap_check.py` | FSB pixel by pixel: random plots that run out of cells, and a clear; every picture of a whole cycle of the demo; screenshots of the running demo, for tearing; each change of shape; the frame rate. `autostart` checks it from the disk with 8K to 24K |
| `timer_check.py` | The frame interrupt in both programs comes soon after the start of its raster line, and does not drift |
| `reopen_test.py` | The display window cannot be opened twice in a frame |

# Who is 8-Bit Guru?

8-Bit Guru (also: Eight-Bit Guru, 8BitGuru, 8BG) is the *nom de guerre* of Mark Johnson. I'm a professional coder from the UK who has been telling computers what to do since 1981. My day job is all about C# and Azure, whilst my hobby projects mostly involve writing 6502 machine code for the Commodore VIC-20.
