// Full Screen Bitmap runtime RAM labels
// Copyright (C) 2026 8BitGuru <the8bitguru@gmail.com>

.filenamespace FSB_runtime_memory

// Zero-page - BASIC working storage, which is free because the program never returns to BASIC. $04 is VIDEOFLG

// Plotting
.label PLOTX            = $0005     // Pixel column to plot
.label PLOTYL           = $0006     // Pixel row to plot, lo-byte
.label PLOTYH           = $000B     // Pixel row to plot, hi-byte
.label PENHUE           = $000C     // Colour of the cells plotted in (0-7)
.label CELLPTRL         = $000D     // Screen address of a cell, lo-byte
.label CELLPTRH         = $000E     // Screen address of a cell, hi-byte
.label PATPTRL          = $000F     // Address of a cell's pattern, lo-byte
.label PATPTRH          = $0010     // Address of a cell's pattern, hi-byte
.label NEXTCODE         = $0011     // Next free character code (0=none left)
.label BLANKCODE        = $0012     // Character code of the blank pattern
.label CELLWIDE         = $0013     // Cells across the screen
.label XLIMIT           = $0014     // Pixels across the screen (0=256)
.label YLIMITL          = $0015     // Pixel rows on the screen, lo-byte
.label YLIMITH          = $0016     // Pixel rows on the screen, hi-byte
.label FRAMECNT         = $0017     // Frames since the display was set up, which a program can wait on to keep time with the picture

// Lettering
.label LETX             = $0018     // Pixel column of the letter's left edge
.label LETYL            = $0019     // Pixel row of the letter's top, lo-byte
.label LETYH            = $001A     // Pixel row of the letter's top, hi-byte
.label LETSCALE         = $001B     // Size of the letters (1=8 x 8 pixels, 2=16 x 16)
.label LETBITS          = $001C     // Pixels of the font row being drawn, shifted out from b7
.label LETROW           = $001D     // Font row being drawn (0-7)
.label LETBIT           = $001E     // Font column being drawn (0-7)
.label FONTPTRL         = $001F     // Address of the letter in the font, lo-byte
.label FONTPTRH         = $0020     // Address of the letter in the font, hi-byte
.label STRPTRL          = $0021     // Address of the string being drawn, lo-byte
.label STRPTRH          = $0022     // Address of the string being drawn, hi-byte
.label STRIDX           = $0023     // Index of the next character of the string

// Drawing window and its line drawing
.label LINEX0           = $0024     // Line: first end's pixel column in the window (0-159)
.label LINEY0           = $0025     // Line: first end's pixel row in the window (0-159)
.label LINEX1           = $0026     // Line: second end's pixel column
.label LINEY1           = $0027     // Line: second end's pixel row
.label LINEDX           = $0028     // Line: pixels across
.label LINEDY           = $0029     // Line: pixels up or down
.label LINEERR          = $002A     // Line: Bresenham error term
.label LINECOUNT        = $002B     // Line: pixels left to set
.label LINEMASK         = $002C     // Line: the bit of the pixel in its pattern byte
.label LINECELLX        = $002D     // Line: cell column of the pixel
.label LINECELLY        = $002E     // Line: cell row of the pixel
.label LINENEW          = $002F     // Line: the pixel is in another cell from the last (0=no, !0=yes)
.label LINESAVEY        = $0030     // Line: the pixel's line in its cell, while its cell is found
.label BACKNEXT         = $0031     // Window: next free pattern of the buffer being drawn
.label BACKLEFT         = $0032     // Window: free patterns of the buffer being drawn
.label BACKPOOL         = $0033     // Window: buffer being drawn (0 or 1)
.label POOLCODE         = $0034     // Window: first pattern of each buffer (2 bytes to $0035)
.label WINBASEL         = $0036     // Window: screen address of its top left cell, lo-byte
.label WINBASEH         = $0037     // Window: screen address of its top left cell, hi-byte
.label FLIPRASTER       = $0038     // Window: value of $9004 at which its cells are swapped
.label MAPPTRL          = $0039     // Window: row of Window_Map being copied, lo-byte
.label MAPPTRH          = $003A     // Window: row of Window_Map being copied, hi-byte
.label WINPTRL          = $003B     // Window: screen row being written, lo-byte
.label WINPTRH          = $003C     // Window: screen row being written, hi-byte
.label FLIPCOUNT        = $003D     // Window: number of swaps made
.label RESERVEN         = $003E     // Patterns asked for in a reservation

// Scroller, which runs in the IRQ, so these are its own
.label SCRTEXTL         = $0050     // Scroller: next character of its text, lo-byte
.label SCRTEXTH         = $0051     // Scroller: next character of its text, hi-byte
.label SCRSTARTL        = $0052     // Scroller: start of its text, lo-byte
.label SCRSTARTH        = $0053     // Scroller: start of its text, hi-byte
.label SCRBITS          = $0054     // Scroller: pixel columns of the character still to come in
.label SCRROWS          = $0055     // Scroller: the character's 8 rows, shifted out from b7 (8 bytes to $005C)
.label SCRFONTL         = $005D     // Scroller: address of the character in the font, lo-byte
.label SCRFONTH         = $005E     // Scroller: address of the character in the font, hi-byte
.label SCRCOUNTL        = $005F     // Scroller: pixels scrolled, lo-byte
.label SCRCOUNTH        = $0060     // Scroller: pixels scrolled, hi-byte

// Demo
.label DEMOPARM         = $0040     // The demo's layout for the video standard (see FSB_demo_data) (14 bytes to $004D)
.label SHAPE            = $006C     // Demo: shape being spun
.label ANGLE            = $006D     // Demo: step of the spin (0-63)
.label SHOWNFOR         = $006E     // Demo: pictures of the shape drawn
.label VERTPTRL         = $006F     // Demo: the vertices of the picture being drawn, lo-byte
.label VERTPTRH         = $0070     // Demo: the vertices of the picture being drawn, hi-byte
.label EDGEPTRL         = $0071     // Demo: the shape's edges, lo-byte
.label EDGEPTRH         = $0072     // Demo: the shape's edges, hi-byte
.label EDGEIDX          = $0073     // Demo: next byte of the edges
.label CHASEPHASE       = $0074     // Demo: step of the colours running around the frame (the IRQ's)
.label CHASEIDX         = $0075     // Demo: frame cell being coloured (the IRQ's)
.label CHASEPTRL        = $0076     // Demo: colour memory of the frame cell, lo-byte (the IRQ's)
.label CHASEPTRH        = $0077     // Demo: colour memory of the frame cell, hi-byte (the IRQ's)
.label TILEPTRL         = $0078     // Demo: next byte of the frame's tiles, lo-byte (set-up only)
.label TILEPTRH         = $0079     // Demo: next byte of the frame's tiles, hi-byte (set-up only)
.label CELLADRL         = $007A     // Demo: screen address of a cell being set up, lo-byte (set-up only)
.label CELLADRH         = $007B     // Demo: screen address of a cell being set up, hi-byte (set-up only)
.label TILEBASE         = $007C     // Demo: code of the first of the frame's tiles (set-up only)

// RAM - $0200-$0258 is the BASIC input buffer, which the program does not use
.label Row_Cells_Lo     = $0200     // Screen address of the first cell of each row, lo-bytes (19 bytes to $0212)
.label Row_Cells_Hi     = $0213     // Screen address of the first cell of each row, hi-bytes (19 bytes to $0225)
.label Frame_Hook       = $0226     // Address of the program's routine that run_frame calls from the IRQ every frame (2 bytes to $0227)
