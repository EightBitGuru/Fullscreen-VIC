// Full Screen Bitmap constants and memory map
// Copyright (C) 2026 8BitGuru <the8bitguru@gmail.com>

.filenamespace FSB_runtime_constants

// Memory map. The program needs an 8K expansion (BLK1) for its code, and gives the 4K of on-board RAM at $1000 to the VIC
.label PROGRAM_BASE     = $1201     // Start of BASIC with 8K or more of expansion
.label CODE_BASE        = 8192      // The program, in BLK1 (decimal, as the BASIC line's SYS has it)
.label MEMORY_TOP       = $4000     // The end of BLK1
.label BITMAP           = $1000     // 256 cell patterns of 16 bytes, one for each character code ($1000-$1FFF)
.label MATRIX           = $1000     // The screen, which takes the memory of the first character codes

// $9005: screen address b13-10 in b7-4 and character address b13-10 in b3-0, both $1000 (the VIC's $3000)
.label SCREEN_ADDRESS   = (((($2000 | MATRIX) >> 10) & 15) << 4) | ((($2000 | BITMAP) >> 10) & 15)

// The screen is a window of 8 x 16 pixel cells that fills the picture. Every cell starts by showing one blank pattern, and gets a pattern of its own the
// first time that a pixel is plotted in it, so the pixels can be anywhere on the screen until the patterns run out. The screen itself takes the first
// character codes (its bytes are their patterns), the code after it is the blank pattern, and the rest are free for cells
.label PAL_ROWS         = 19        // Rows of 16 lines (the last is cut off by the end of the frame: pixel rows 0-292 are on xvic's picture)
.label PAL_CELLS        = FST_runtime_constants.PAL_COLUMNS * PAL_ROWS       // 608
.label PAL_BLANK        = PAL_CELLS / 16            // Code of the blank pattern; codes above it are free: 217 cells can have pixels
.label PAL_XLIMIT       = (FST_runtime_constants.PAL_COLUMNS * 8) & $FF      // Pixels across, with 256 as zero
.label PAL_YLIMIT       = PAL_ROWS * 16             // Pixel rows
.label NTSC_ROWS        = 16        // Rows of 16 lines, all on the picture
.label NTSC_CELLS       = FST_runtime_constants.NTSC_COLUMNS * NTSC_ROWS     // 464
.label NTSC_BLANK       = NTSC_CELLS / 16           // Code of the blank pattern: 226 cells can have pixels
.label NTSC_XLIMIT      = FST_runtime_constants.NTSC_COLUMNS * 8
.label NTSC_YLIMIT      = NTSC_ROWS * 16
.errorif mod(PAL_CELLS, 16) != 0 || mod(NTSC_CELLS, 16) != 0, "The screen must end on a character pattern, so that the blank pattern follows it"
.errorif (MATRIX & $3FF) != 0, "The screen must start where colour memory does"

// Offset from a cell's address on the screen to its colour memory, hi-byte
.label COLOUR_OFFSET    = (vic20.colour_ram.COLOUR1 - MATRIX) >> 8

.label FONT             = vic20.character_generator.LCROM       // The upper and lower case characters, for lettering

// The double-buffered drawing window: a block of cells that is drawn out of sight and then swapped in. Each of its two buffers has a pool of patterns
.label WINDOW_COLS      = 20        // Cells across the window (160 pixels)
.label WINDOW_ROWS      = 10        // Cells down the window (160 pixel rows)
.label WINDOW_CELLS     = WINDOW_COLS * WINDOW_ROWS
.label POOL_SIZE        = 80        // Patterns in each buffer: the most cells that one picture in the window can have pixels in
.label Window_Map       = $3F00     // The codes of the cells of the buffer that is being drawn (200 bytes to $3FC7)
.label Spare_Pattern    = $3FD0     // Where drawing goes if a buffer runs out of patterns, so that it is not seen (16 bytes to $3FDF)
.errorif WINDOW_CELLS > 256, "The window's cells are indexed by a byte"

// The full-width scroller, which shifts the 8 lines of its row of cells that start on line SCROLL_LINE of the cell
.label SCROLL_LINE      = 4

// The demo's layout, in cells, and the patterns it takes in this order: the frame's tiles, the scroller's cells, then the window's two buffers
.label TILE_COUNT       = 8         // Patterns of the frame around the screen
.label PAL_SCROLL_CODE  = PAL_BLANK + 1 + TILE_COUNT        // First of the PAL scroller's codes
.label NTSC_SCROLL_CODE = NTSC_BLANK + 1 + TILE_COUNT       // First of the NTSC scroller's codes
.label PAL_SCROLL_ROW   = 16        // Cell row of the scroller
.label NTSC_SCROLL_ROW  = 14
.label PAL_WINDOW_COL   = 6         // Cell column and row of the window
.label PAL_WINDOW_ROW   = 4
.label NTSC_WINDOW_COL  = 5
.label NTSC_WINDOW_ROW  = 3
// $9004 (the raster line over 2) as the VIC starts on the lines below the window, when its cells can be swapped without tearing
.label PAL_FLIP_RASTER  = (FST_runtime_constants.PAL_TOPLINE + 16 * (PAL_WINDOW_ROW + WINDOW_ROWS)) / 2 + 1
.label NTSC_FLIP_RASTER = (FST_runtime_constants.NTSC_TOPLINE + 16 * (NTSC_WINDOW_ROW + WINDOW_ROWS)) / 2 + 1

// Offsets of the layout for a video standard, which set_up copies to DEMOPARM
.label LAYOUT_WINCOL    = 0         // Cell column of the window
.label LAYOUT_WINROW    = 1         // Cell row of the window
.label LAYOUT_FLIP      = 2         // $9004 at which the window's cells are swapped
.label LAYOUT_SCROLLROW = 3         // Cell row of the scroller
.label LAYOUT_TITLEX    = 4         // Pixel column of the title
.label LAYOUT_COUNT     = 5         // Cells in the frame
.label LAYOUT_TILES     = 6         // Address of the frame's tiles (word)
.label LAYOUT_CELLSL    = 8         // Address of the table of the frame cells' screen addresses, lo-bytes (word)
.label LAYOUT_CELLSH    = 10        // Address of the table of the frame cells' screen addresses, hi-bytes (word)
.label LAYOUT_SHAPES    = 12        // Address of the table of the frame cells' tiles (word)
.label LAYOUT_SIZE      = 14        // Bytes in a layout
