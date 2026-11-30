// Full Screen Bitmap double-buffered drawing window
// Copyright (C) 2026 8BitGuru <the8bitguru@gmail.com>

.filenamespace FSB_window

// A block of WINDOW_COLS x WINDOW_ROWS cells for pictures that move. A picture is drawn into a buffer that is not on the screen, and then the window's
// cells are changed to show it while the VIC is below the window, so that it neither flickers nor tears. Each of the two buffers has a pool of
// POOL_SIZE patterns, and a cell takes one from its buffer's pool when a pixel is first drawn in it. Coordinates are in pixels from the window's top
// left corner: 0-159 across and down
//
// window_open once, then for each picture: window_begin, window_line as many times as needed, window_flip


// Set up the window: take its two pools of patterns
// => X Cell column of the window's left edge
// => Y Cell row of the window's top edge
// => A Value of $9004 at which to swap the window's cells: just below the window
// <= Carry Set if there are not enough free patterns
// Destroys .A, .X and .Y
window_open:
.pc = * "window_open"
{
			sta FSB_runtime_memory.FLIPRASTER				// [3]
			txa												// [2]
			clc												// [2]
			adc FSB_runtime_memory.Row_Cells_Lo,y			// [4]		add the column to the row's address
			sta FSB_runtime_memory.WINBASEL					// [3]
			lda FSB_runtime_memory.Row_Cells_Hi,y			// [4]
			adc #0											// [2]
			sta FSB_runtime_memory.WINBASEH					// [3]
			lda #0											// [2]
			sta FSB_runtime_memory.BACKPOOL					// [3]		draw in the first buffer
			sta FSB_runtime_memory.FLIPCOUNT				// [3]

			lda #FSB_runtime_constants.POOL_SIZE			// [2]
			jsr FSB_graphics.reserve_codes					// [6]		take the first buffer's patterns
			bcs done										// [2/3]
			sta FSB_runtime_memory.POOLCODE					// [3]
			lda #FSB_runtime_constants.POOL_SIZE			// [2]
			jsr FSB_graphics.reserve_codes					// [6]		take the second buffer's patterns
			bcs done										// [2/3]
			sta FSB_runtime_memory.POOLCODE + 1				// [3]
done:		rts												// [6]
}


// Start a new picture, blank, in the buffer that is not on the screen
// Destroys .A and .X
window_begin:
.pc = * "window_begin"
{
			lda FSB_runtime_memory.BLANKCODE				// [3]
			ldx #FSB_runtime_constants.WINDOW_CELLS			// [2]
clearloop:	sta FSB_runtime_constants.Window_Map - 1,x		// [5]		every cell blank
			dex												// [2]
			bne clearloop									// [3/2]	loop until done
			ldx FSB_runtime_memory.BACKPOOL					// [3]
			lda FSB_runtime_memory.POOLCODE,x				// [4]
			sta FSB_runtime_memory.BACKNEXT					// [3]		the buffer's patterns are all free again
			lda #FSB_runtime_constants.POOL_SIZE			// [2]
			sta FSB_runtime_memory.BACKLEFT					// [3]
			rts												// [6]
}


// Move the line's pixel to the next row of pixels: down or up
// => down True to move down
// => .Y The pixel's line in its cell, which is updated
.macro StepRow(down)
{
	.if (down)
	{
			iny												// [2]		next line of the cell
			cpy #16											// [2]
			bne !stepped+									// [3/2]
			ldy #0											// [2]
			inc FSB_runtime_memory.LINECELLY				// [5]		into the cell below
			inc FSB_runtime_memory.LINENEW					// [5]
	}
	else
	{
			dey												// [2]		line above
			bpl !stepped+									// [3/2]
			ldy #15											// [2]
			dec FSB_runtime_memory.LINECELLY				// [5]		into the cell above
			inc FSB_runtime_memory.LINENEW					// [5]
	}
!stepped:
}


// Move the line's pixel one column to the right
.macro StepColumn()
{
			lsr FSB_runtime_memory.LINEMASK					// [5]		next bit of the pattern byte
			bcc !stepped+									// [3/2]
			ror FSB_runtime_memory.LINEMASK					// [5]		back to the left bit
			inc FSB_runtime_memory.LINECELLX				// [5]		of the cell to the right
			inc FSB_runtime_memory.LINENEW					// [5]
!stepped:
}


// Set the line's pixel, finding its cell's pattern first if it has moved to another cell
.macro SetPixel()
{
			lda FSB_runtime_memory.LINENEW					// [3]		check for a new cell
			beq !same+										// [3/2]
			jsr line_cell									// [6]		find its pattern
!same:		lda (FSB_runtime_memory.PATPTRL),y				// [5]
			ora FSB_runtime_memory.LINEMASK					// [3]
			sta (FSB_runtime_memory.PATPTRL),y				// [6]		set the pixel
}


// The loop for a line that goes further across than up or down: a pixel in each column (Bresenham)
// => down True if the line goes down
.macro AcrossLoop(down)
{
pixel:		SetPixel()
			dec FSB_runtime_memory.LINECOUNT				// [5]
			beq finished									// [2/3]	done at the end of the line
			StepColumn()
			lda FSB_runtime_memory.LINEERR					// [3]
			sec												// [2]
			sbc FSB_runtime_memory.LINEDY					// [3]
			bcs keep										// [3/2]
			adc FSB_runtime_memory.LINEDX					// [3]		Carry is clear
			sta FSB_runtime_memory.LINEERR					// [3]
			StepRow(down)
			jmp pixel										// [3]
keep:		sta FSB_runtime_memory.LINEERR					// [3]
			jmp pixel										// [3]
finished:	rts												// [6]
}


// The loop for a line that goes further up or down than across: a pixel in each row (Bresenham)
// => down True if the line goes down
.macro AlongLoop(down)
{
pixel:		SetPixel()
			dec FSB_runtime_memory.LINECOUNT				// [5]
			beq finished									// [2/3]	done at the end of the line
			StepRow(down)
			lda FSB_runtime_memory.LINEERR					// [3]
			sec												// [2]
			sbc FSB_runtime_memory.LINEDX					// [3]
			bcs keep										// [3/2]
			adc FSB_runtime_memory.LINEDY					// [3]		Carry is clear
			sta FSB_runtime_memory.LINEERR					// [3]
			StepColumn()
			jmp pixel										// [3]
keep:		sta FSB_runtime_memory.LINEERR					// [3]
			jmp pixel										// [3]
finished:	rts												// [6]
}


// Draw a straight line in the picture being drawn
// => LINEX0, LINEY0 One end (0-159)
// => LINEX1, LINEY1 The other end (0-159)
// Destroys .A, .X, .Y and the line's ends
window_line:
.pc = * "window_line"
{
			// draw from left to right: swap the ends if the first is to the right of the second
			lda FSB_runtime_memory.LINEX1					// [3]
			cmp FSB_runtime_memory.LINEX0					// [3]
			bcs ordered										// [3/2]
			ldx FSB_runtime_memory.LINEX0					// [3]
			sta FSB_runtime_memory.LINEX0					// [3]
			stx FSB_runtime_memory.LINEX1					// [3]
			lda FSB_runtime_memory.LINEY0					// [3]
			ldx FSB_runtime_memory.LINEY1					// [3]
			stx FSB_runtime_memory.LINEY0					// [3]
			sta FSB_runtime_memory.LINEY1					// [3]

			// set up the first pixel
ordered:	sec												// [2]
			lda FSB_runtime_memory.LINEX1					// [3]
			sbc FSB_runtime_memory.LINEX0					// [3]
			sta FSB_runtime_memory.LINEDX					// [3]		pixels across
			lda FSB_runtime_memory.LINEX0					// [3]
			lsr												// [2]
			lsr												// [2]
			lsr												// [2]
			sta FSB_runtime_memory.LINECELLX				// [3]
			lda FSB_runtime_memory.LINEX0					// [3]
			and #7											// [2]
			tax												// [2]
			lda FSB_graphics.BITMASKS,x						// [4]
			sta FSB_runtime_memory.LINEMASK					// [3]
			lda FSB_runtime_memory.LINEY0					// [3]
			lsr												// [2]
			lsr												// [2]
			lsr												// [2]
			lsr												// [2]
			sta FSB_runtime_memory.LINECELLY				// [3]
			lda #1											// [2]
			sta FSB_runtime_memory.LINENEW					// [3]		the first pixel needs its cell
			lda FSB_runtime_memory.LINEY0					// [3]
			and #15											// [2]
			tay												// [2]		.Y = line of the cell

			// pick the loop: up or down, and mostly across or mostly along
			lda FSB_runtime_memory.LINEY1					// [3]
			sec												// [2]
			sbc FSB_runtime_memory.LINEY0					// [3]
			bcc upwards										// [2/3]
			sta FSB_runtime_memory.LINEDY					// [3]
			cmp FSB_runtime_memory.LINEDX					// [3]
			beq downacross									// [2/3]
			bcs downalong									// [2/3]
downacross:	jsr start_across								// [6]
			jmp down_across									// [3]
downalong:	jsr start_along									// [6]
			jmp down_along									// [3]
upwards:	eor #$FF										// [2]		make the distance positive
			adc #1											// [2]		Carry is clear
			sta FSB_runtime_memory.LINEDY					// [3]
			cmp FSB_runtime_memory.LINEDX					// [3]
			beq upacross									// [2/3]
			bcs upalong										// [2/3]
upacross:	jsr start_across								// [6]
			jmp up_across									// [3]
upalong:	jsr start_along									// [6]
			jmp up_along									// [3]

down_across:
	{
			AcrossLoop(true)
	}
up_across:
	{
			AcrossLoop(false)
	}
down_along:
	{
			AlongLoop(true)
	}
up_along:
	{
			AlongLoop(false)
	}

// Set the pixel count and the error term for a line mostly across
start_across:
			ldx FSB_runtime_memory.LINEDX					// [3]
			txa												// [2]
			lsr												// [2]
			sta FSB_runtime_memory.LINEERR					// [3]		half the distance across
			inx												// [2]
			stx FSB_runtime_memory.LINECOUNT				// [3]		a pixel for each column
			rts												// [6]

// Set the pixel count and the error term for a line mostly up or down
start_along:
			ldx FSB_runtime_memory.LINEDY					// [3]
			txa												// [2]
			lsr												// [2]
			sta FSB_runtime_memory.LINEERR					// [3]		half the distance up or down
			inx												// [2]
			stx FSB_runtime_memory.LINECOUNT				// [3]		a pixel for each row
			rts												// [6]
}


// Point at the pattern of the line pixel's cell in the picture being drawn, taking a pattern from the buffer's pool if the cell is blank. With the pool
// used up, point at Spare_Pattern, which is not shown
// => LINECELLX, LINECELLY The cell in the window
// => .Y Preserved
line_cell:
.pc = * "line_cell"
{
			sty FSB_runtime_memory.LINESAVEY				// [3]
			lda #0											// [2]
			sta FSB_runtime_memory.LINENEW					// [3]
			ldx FSB_runtime_memory.LINECELLY				// [3]
			lda WINDOW_ROW_STARTS,x							// [4]
			clc												// [2]
			adc FSB_runtime_memory.LINECELLX				// [3]
			tax												// [2]		index of the cell in the window
			lda FSB_runtime_constants.Window_Map,x			// [4]
			cmp FSB_runtime_memory.BLANKCODE				// [3]
			bne found										// [3/2]
			lda FSB_runtime_memory.BACKLEFT					// [3]
			beq nopattern									// [2/3]
			dec FSB_runtime_memory.BACKLEFT					// [5]
			lda FSB_runtime_memory.BACKNEXT					// [3]
			inc FSB_runtime_memory.BACKNEXT					// [5]
			sta FSB_runtime_constants.Window_Map,x			// [5]		give the cell the pattern
			jsr FSB_graphics.pattern_address				// [6]
			ldy #0											// [2]		clear it, unrolled for speed
			tya												// [2]
	.for (var line = 0; line < 15; line++)
	{
			sta (FSB_runtime_memory.PATPTRL),y				// [6]
			iny												// [2]
	}
			sta (FSB_runtime_memory.PATPTRL),y				// [6]
			ldy FSB_runtime_memory.LINESAVEY				// [3]
			rts												// [6]

found:		jsr FSB_graphics.pattern_address				// [6]
			ldy FSB_runtime_memory.LINESAVEY				// [3]
			rts												// [6]

nopattern:	lda #<FSB_runtime_constants.Spare_Pattern		// [2]
			sta FSB_runtime_memory.PATPTRL					// [3]
			lda #>FSB_runtime_constants.Spare_Pattern		// [2]
			sta FSB_runtime_memory.PATPTRH					// [3]
			ldy FSB_runtime_memory.LINESAVEY				// [3]
			rts												// [6]
}


// Show the picture that has been drawn: wait until the VIC is just below the window, then give the window's cells their new codes, top row first,
// which is far ahead of the VIC coming round to them again. The next picture is drawn in the other buffer
// Destroys .A, .X and .Y
window_flip:
.pc = * "window_flip"
{
waitloop:	lda vic20.vic.VCRASTER							// [4]		get raster line (b8-1)
			cmp FSB_runtime_memory.FLIPRASTER				// [3]
			bne waitloop									// [3/2]	loop until the VIC is just below the window

			lda #<FSB_runtime_constants.Window_Map			// [2]
			sta FSB_runtime_memory.MAPPTRL					// [3]
			lda #>FSB_runtime_constants.Window_Map			// [2]
			sta FSB_runtime_memory.MAPPTRH					// [3]
			lda FSB_runtime_memory.WINBASEL					// [3]
			sta FSB_runtime_memory.WINPTRL					// [3]
			lda FSB_runtime_memory.WINBASEH					// [3]
			sta FSB_runtime_memory.WINPTRH					// [3]
			ldx #FSB_runtime_constants.WINDOW_ROWS			// [2]
rowloop:	ldy #FSB_runtime_constants.WINDOW_COLS - 1		// [2]
cellloop:	lda (FSB_runtime_memory.MAPPTRL),y				// [5]
			sta (FSB_runtime_memory.WINPTRL),y				// [6]
			dey												// [2]
			bpl cellloop									// [3/2]	loop until the row is done
			lda FSB_runtime_memory.MAPPTRL					// [3]
			clc												// [2]
			adc #FSB_runtime_constants.WINDOW_COLS			// [2]		next row of the buffer (it does not leave its page)
			sta FSB_runtime_memory.MAPPTRL					// [3]
			lda FSB_runtime_memory.WINPTRL					// [3]
			clc												// [2]
			adc FSB_runtime_memory.CELLWIDE					// [3]		next row of the screen
			sta FSB_runtime_memory.WINPTRL					// [3]
			bcc samepage									// [3/2]
			inc FSB_runtime_memory.WINPTRH					// [5]
samepage:	dex												// [2]
			bne rowloop										// [3/2]	loop until the window is done

			lda FSB_runtime_memory.BACKPOOL					// [3]
			eor #1											// [2]		draw the next picture in the other buffer
			sta FSB_runtime_memory.BACKPOOL					// [3]
			inc FSB_runtime_memory.FLIPCOUNT				// [5]
			rts												// [6]
}


// Colour all of the window's cells, which is the colour of whatever is drawn in them, in either buffer
// => A Colour (0-7)
// Destroys .A, .X and .Y
window_colour:
.pc = * "window_colour"
{
			pha												// [3]
			lda FSB_runtime_memory.WINBASEL					// [3]
			sta FSB_runtime_memory.WINPTRL					// [3]
			lda FSB_runtime_memory.WINBASEH					// [3]
			clc												// [2]
			adc #FSB_runtime_constants.COLOUR_OFFSET		// [2]		move from the screen to colour memory
			sta FSB_runtime_memory.WINPTRH					// [3]
			pla												// [4]
			ldx #FSB_runtime_constants.WINDOW_ROWS			// [2]
rowloop:	ldy #FSB_runtime_constants.WINDOW_COLS - 1		// [2]
cellloop:	sta (FSB_runtime_memory.WINPTRL),y				// [6]
			dey												// [2]
			bpl cellloop									// [3/2]	loop until the row is done
			pha												// [3]
			lda FSB_runtime_memory.WINPTRL					// [3]
			clc												// [2]
			adc FSB_runtime_memory.CELLWIDE					// [3]
			sta FSB_runtime_memory.WINPTRL					// [3]
			bcc samepage									// [3/2]
			inc FSB_runtime_memory.WINPTRH					// [5]
samepage:	pla												// [4]
			dex												// [2]
			bne rowloop										// [3/2]	loop until the window is done
			rts												// [6]
}


WINDOW_ROW_STARTS:		// Index of the first cell of each row of the window
.pc = * "WINDOW_ROW_STARTS"	// WINDOW_ROWS bytes
.fill FSB_runtime_constants.WINDOW_ROWS, i * FSB_runtime_constants.WINDOW_COLS
.errorif (>FSB_runtime_constants.Window_Map) != (>(FSB_runtime_constants.Window_Map + FSB_runtime_constants.WINDOW_CELLS - 1)), "Window_Map crosses a page"
