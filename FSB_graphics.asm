// Full Screen Bitmap clearing and pixel plotting
// Copyright (C) 2026 8BitGuru <the8bitguru@gmail.com>

.filenamespace FSB_graphics

// Work out where each row of cells starts on the screen, and clear the bitmap
// => CELLWIDE Cells across the screen
// => BLANKCODE Code of the blank pattern
initialise_bitmap:
.pc = * "initialise_bitmap"
{
			lda #<FSB_runtime_constants.MATRIX				// [2]		get address of the first row lo-byte
			ldy #>FSB_runtime_constants.MATRIX				// [2]		get address of the first row hi-byte
			ldx #0											// [2]		set first row
rowloop:	sta FSB_runtime_memory.Row_Cells_Lo,x			// [5]		set row address lo-byte
			pha												// [3]
			tya												// [2]
			sta FSB_runtime_memory.Row_Cells_Hi,x			// [5]		set row address hi-byte
			pla												// [4]
			clc												// [2]
			adc FSB_runtime_memory.CELLWIDE					// [3]		add a row
			bcc samepage									// [3/2]
			iny												// [2]
samepage:	inx												// [2]		next row
			cpx #FSB_runtime_constants.PAL_ROWS				// [2]		check for the last row of the taller screen
			bne rowloop										// [3/2]	loop until done
// Fall-through into clear_bitmap
}


// Clear the bitmap: every cell shows the blank pattern, and every pattern after it is free
// => CELLWIDE Cells across the screen
// => BLANKCODE Code of the blank pattern, which is the screen's size in patterns of 16 bytes
// Destroys .A, .X, .Y and PATPTRL/H
clear_bitmap:
.pc = * "clear_bitmap"
{
			// fill the screen, which is BLANKCODE x 16 bytes, with the blank code
			lda #<FSB_runtime_constants.MATRIX				// [2]
			sta FSB_runtime_memory.PATPTRL					// [3]		set screen address lo-byte
			lda #>FSB_runtime_constants.MATRIX				// [2]
			sta FSB_runtime_memory.PATPTRH					// [3]		set screen address hi-byte
			ldx FSB_runtime_memory.BLANKCODE				// [3]		get the screen's size in 16s of bytes
sixteen:	ldy #15											// [2]		set last byte of 16
			lda FSB_runtime_memory.BLANKCODE				// [3]
fillloop:	sta (FSB_runtime_memory.PATPTRL),y				// [6]		set a cell
			dey												// [2]
			bpl fillloop									// [3/2]	loop until done
			jsr next_sixteen								// [6]		move on 16 bytes
			dex												// [2]
			bne sixteen										// [3/2]	loop until the screen is done

			// the blank pattern follows the screen: clear it
			ldy #15											// [2]		set last byte
			lda #0											// [2]
blankloop:	sta (FSB_runtime_memory.PATPTRL),y				// [6]		clear a byte
			dey												// [2]
			bpl blankloop									// [3/2]	loop until done

			ldx FSB_runtime_memory.BLANKCODE				// [3]
			inx												// [2]
			stx FSB_runtime_memory.NEXTCODE					// [3]		the first free code is the one after the blank
			rts												// [6]
}


// Move PATPTRL/H on by 16 bytes
// <= A Destroyed
next_sixteen:
.pc = * "next_sixteen"
{
			lda FSB_runtime_memory.PATPTRL					// [3]
			clc												// [2]
			adc #16											// [2]
			sta FSB_runtime_memory.PATPTRL					// [3]
			bcc done										// [3/2]
			inc FSB_runtime_memory.PATPTRH					// [5]
done:		rts												// [6]
}


// Set a pixel, and the colour of its cell
// => PLOTX Pixel column (0-255 on PAL, 0-231 on NTSC)
// => PLOTYL/H Pixel row (0-303 on PAL, of which 0-292 are on xvic's picture, and 0-255 on NTSC)
// => PENHUE Colour (0-7)
// <= Carry Set if the pixel was not plotted: it is off the screen, or it needs a pattern for its cell and there is none left
// Destroys .A, .X and .Y
plot_pixel:
.pc = * "plot_pixel"
{
			// check the pixel is on the screen
			lda FSB_runtime_memory.XLIMIT					// [3]		get pixels across
			beq xinside										// [3/2]	every column is inside when there are 256
			lda FSB_runtime_memory.PLOTX					// [3]
			cmp FSB_runtime_memory.XLIMIT					// [3]
			bcs outside										// [2/3]
xinside:	lda FSB_runtime_memory.PLOTYL					// [3]
			cmp FSB_runtime_memory.YLIMITL					// [3]
			lda FSB_runtime_memory.PLOTYH					// [3]
			sbc FSB_runtime_memory.YLIMITH					// [3]		Carry is set if the row is at or past the limit
			bcs outside										// [2/3]

			// find the cell: row = y / 16, column = x / 8
			lda FSB_runtime_memory.PLOTYL					// [3]
			lsr												// [2]		divide by 16
			lsr												// [2]
			lsr												// [2]
			lsr												// [2]
			ldx FSB_runtime_memory.PLOTYH					// [3]
			beq rowfound									// [3/2]
			ora #16											// [2]		rows 16 and on
rowfound:	tax												// [2]
			lda FSB_runtime_memory.PLOTX					// [3]
			lsr												// [2]		divide by eight
			lsr												// [2]
			lsr												// [2]
			clc												// [2]
			adc FSB_runtime_memory.Row_Cells_Lo,x			// [4]		add the row's address
			sta FSB_runtime_memory.CELLPTRL					// [3]
			lda FSB_runtime_memory.Row_Cells_Hi,x			// [4]
			adc #0											// [2]
			sta FSB_runtime_memory.CELLPTRH					// [3]

			// a blank cell needs a pattern of its own
			ldy #0											// [2]
			lda (FSB_runtime_memory.CELLPTRL),y				// [5]		get the cell's code
			cmp FSB_runtime_memory.BLANKCODE				// [3]
			bne found										// [3/2]
			lda FSB_runtime_memory.NEXTCODE					// [3]		get the next free code
			beq outside										// [2/3]	scram if there is none
			sta (FSB_runtime_memory.CELLPTRL),y				// [6]		give it to the cell
			inc FSB_runtime_memory.NEXTCODE					// [5]		it wraps to zero after the last
			jsr pattern_address								// [6]		find its pattern
			ldy #15											// [2]		set last byte
			lda #0											// [2]
clearloop:	sta (FSB_runtime_memory.PATPTRL),y				// [6]		clear the pattern
			dey												// [2]
			bpl clearloop									// [3/2]	loop until done
			iny												// [2]		.Y = 0
			lda (FSB_runtime_memory.CELLPTRL),y				// [5]		get the cell's code back

found:		jsr pattern_address								// [6]		find the cell's pattern

			// colour the cell
			lda FSB_runtime_memory.CELLPTRH					// [3]
			clc												// [2]
			adc #FSB_runtime_constants.COLOUR_OFFSET		// [2]		move from the screen to colour memory
			sta FSB_runtime_memory.CELLPTRH					// [3]
			lda FSB_runtime_memory.PENHUE					// [3]
			sta (FSB_runtime_memory.CELLPTRL),y				// [6]		set its colour (.Y = 0)

			// set the pixel
			lda FSB_runtime_memory.PLOTYL					// [3]
			and #15											// [2]		line of the pattern
			tay												// [2]
			lda FSB_runtime_memory.PLOTX					// [3]
			and #7											// [2]		pixel of the line
			tax												// [2]
			lda BITMASKS,x									// [4]
			ora (FSB_runtime_memory.PATPTRL),y				// [5]
			sta (FSB_runtime_memory.PATPTRL),y				// [6]
			clc												// [2]		plotted
			rts												// [6]

outside:	sec												// [2]		not plotted
			rts												// [6]
}


// Point at the pattern of a character code: BITMAP + code x 16
// => A Character code
// <= PATPTRL/H Address of its pattern
// => .Y Preserved
pattern_address:
.pc = * "pattern_address"
{
			pha												// [3]
			asl												// [2]		multiply the low nibble by 16
			asl												// [2]
			asl												// [2]
			asl												// [2]
			sta FSB_runtime_memory.PATPTRL					// [3]
			pla												// [4]
			lsr												// [2]		the high nibble is the page
			lsr												// [2]
			lsr												// [2]
			lsr												// [2]
			ora #>FSB_runtime_constants.BITMAP				// [2]
			sta FSB_runtime_memory.PATPTRH					// [3]
			rts												// [6]
}


// Set aside a run of patterns, which plot_pixel will not then use: for tiles that many cells show, or for cells that a program draws itself
// => A Patterns wanted (1 or more)
// <= A First of them
// <= Carry Set if there are not that many free, and none are taken
// Destroys RESERVEN
reserve_codes:
.pc = * "reserve_codes"
{
			sta FSB_runtime_memory.RESERVEN					// [3]		stash the count
			lda FSB_runtime_memory.NEXTCODE					// [3]		get the next free code
			beq none										// [2/3]	there are none left
			clc												// [2]
			adc FSB_runtime_memory.RESERVEN					// [3]		find the code after them
			bcc fits										// [3/2]
			bne none										// [2/3]	past code 255 by more than the last one
fits:		ldx FSB_runtime_memory.NEXTCODE					// [3]		get the first of them
			sta FSB_runtime_memory.NEXTCODE					// [3]		take them (zero if they were the last)
			txa												// [2]
			clc												// [2]
			rts												// [6]
none:		sec												// [2]
			rts												// [6]
}


BITMASKS:				// The bit of each pixel in a pattern byte, left to right
.pc = * "BITMASKS"		// 8 bytes
.byte $80, $40, $20, $10, $08, $04, $02, $01
.errorif (<BITMASKS) > 248, "BITMASKS crosses a page: a plot would take an extra cycle"
