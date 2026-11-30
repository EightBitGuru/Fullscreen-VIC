// Full Screen Text display constants and memory map
// Copyright (C) 2026 8BitGuru <the8bitguru@gmail.com>

.filenamespace FST_text_constants

// Memory map, for an unexpanded VIC-20, which has RAM at $1000-$1FFF. The loader moves the program here whatever memory is fitted
.label PROGRAM_BASE     = $1001     // Start of BASIC on an unexpanded VIC-20, where the program is built to run
.label SCREEN           = $1800     // The screen for both video standards, which is the start of colour memory too (b9-0 are zero)
.label Top_Hues         = $1CA0     // PAL colours of the top rows, which share colour memory with the bottom rows (160 bytes to $1D3F)
.label Bottom_Hues      = $1D40     // PAL colours of the bottom rows (160 bytes to $1DDF)

// $9005: screen address b13-10 in b7-4, and the character set in b3-0: the upper and lower case ROM at $8800
.label SCREEN_ADDRESS   = (((($2000 | SCREEN) >> 10) & 15) << 4) | 2

// PAL display: one window of 32 x 37 characters, with all of its characters in memory. It has 1184 cells and colour memory has 1024, so the last 160
// cells (the bottom rows) share their colour memory with the first 160 (the top rows). The colours are swapped twice a frame: the bottom rows' go in
// after the VIC has shown the top rows, and the top rows' go back after it has shown the bottom rows
.label PAL_ROWS         = 37        // Character rows (the last is cut off by the end of the frame)
.label PAL_SHARED_CELLS = FST_runtime_constants.PAL_COLUMNS * PAL_ROWS - 1024      // Cells at the bottom that share colour memory with cells at the top
.label PAL_SHARED_ROWS  = PAL_SHARED_CELLS / FST_runtime_constants.PAL_COLUMNS     // Rows at each end that share colour memory
.label PAL_BOTTOM_ROW   = PAL_ROWS - PAL_SHARED_ROWS        // First of the bottom rows
.label PAL_HALF_FRAME   = FST_runtime_constants.PAL_FRAME / 2   // The PAL display's timer period: two IRQs a frame, 156 raster lines apart
.label PAL_HALF_LATCH   = PAL_HALF_FRAME - 2    // The timer latch for that period (the 6522 counts the latch plus 2)
.label PAL_MIDDLE_LINE  = PAL_HALF_FRAME / FST_runtime_constants.PAL_LINE   // Raster line of the second IRQ
.label PAL_MIDDLE_TEST  = PAL_MIDDLE_LINE / 4           // $9004 (the raster line over 2) is below this at the top IRQ and above it at the middle one
.errorif PAL_SHARED_ROWS * FST_runtime_constants.PAL_COLUMNS != PAL_SHARED_CELLS, "The shared cells must be whole rows"
.errorif mod(FST_runtime_constants.PAL_FRAME, 2) != 0 || PAL_MIDDLE_LINE * FST_runtime_constants.PAL_LINE != PAL_HALF_FRAME, "Half a PAL frame must be a whole number of raster lines"
// the middle IRQ has to come after the VIC has shown the top rows, and leave time to swap the colours (under 30 lines) before it shows the bottom rows
.errorif PAL_MIDDLE_LINE < FST_runtime_constants.PAL_TOPLINE + 8 * PAL_SHARED_ROWS || PAL_MIDDLE_LINE + 30 > FST_runtime_constants.PAL_TOPLINE + 8 * PAL_BOTTOM_ROW, "The middle IRQ is outside the time for the bottom rows' colours"

// NTSC display: one window of 29 x 32 characters. It has 928 cells, fewer than the 1024 of colour memory, so every cell has its own colour memory,
// and nothing has to happen during the frame
.label NTSC_ROWS        = 32        // Character rows
.errorif FST_runtime_constants.NTSC_COLUMNS * NTSC_ROWS > 1024, "The NTSC screen has more cells than colour memory"
.errorif (SCREEN & $3FF) != 0, "The screen must start where colour memory does"
.errorif Top_Hues < SCREEN + FST_runtime_constants.PAL_COLUMNS * PAL_ROWS || Bottom_Hues < Top_Hues + PAL_SHARED_CELLS, "The colour buffers overlap the screen or each other"

// Page text control bytes (screen codes are below $80)
.label PAGE_HUE         = $80       // $80-$87: set the colour (0-7) of the characters that follow
.label PAGE_NEWLINE     = $F0       // Start a new row
.label PAGE_PAL         = $F1       // The text that follows is for PAL only
.label PAGE_NTSC        = $F2       // The text that follows is for NTSC only
.label PAGE_BOTH        = $F3       // The text that follows is for both
.label PAGE_END         = $FF       // End of the page
.label HARD_SPACE       = $60       // A space that is kept, and that no line is broken at (used to centre the titles)
