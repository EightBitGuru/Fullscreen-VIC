// Full Screen Bitmap full-width smooth scroller
// Copyright (C) 2026 8BitGuru <the8bitguru@gmail.com>

.filenamespace FSB_scroller

// A line of text that moves across the whole width of the screen a pixel at a time, in a row of cells whose patterns are one run of codes, left to
// right. The patterns are shifted where they are, with an unrolled chain of ROL for each standard, so the codes are fixed when the program is built
// (PAL_SCROLL_CODE and NTSC_SCROLL_CODE). scroll_step is fast enough to call from the IRQ every frame

// Shift 8 lines of a row of cells one pixel left, bringing in a pixel from the top of each byte of SCRROWS
// => first Code of the left cell's pattern
// => cols Cells in the row
.macro ShiftRows(first, cols)
{
	.for (var line = 0; line < 8; line++)
	{
			asl FSB_runtime_memory.SCRROWS + line			// [5]		next pixel of the line into Carry
		.for (var col = cols - 1; col >= 0; col--)
		{
			rol FSB_runtime_constants.BITMAP + (first + col) * 16 + FSB_runtime_constants.SCROLL_LINE + line	// [6]
		}
	}
			rts												// [6]
}


// Set the text to scroll, which repeats
// => A Text address lo-byte
// => X Text address hi-byte
// The text is screen codes of the upper and lower case characters, ending with $FF
scroll_open:
.pc = * "scroll_open"
{
			sta FSB_runtime_memory.SCRSTARTL				// [3]
			stx FSB_runtime_memory.SCRSTARTH				// [3]
			sta FSB_runtime_memory.SCRTEXTL					// [3]
			stx FSB_runtime_memory.SCRTEXTH					// [3]
			lda #0											// [2]
			sta FSB_runtime_memory.SCRBITS					// [3]
			sta FSB_runtime_memory.SCRCOUNTL				// [3]
			sta FSB_runtime_memory.SCRCOUNTH				// [3]
			rts												// [6]
}


// Move the text on by a pixel (about 1700 cycles)
// => VIDEOFLG Video standard
// Destroys .A and .Y
scroll_step:
.pc = * "scroll_step"
{
			lda FSB_runtime_memory.SCRBITS					// [3]		check for the end of a character
			bne shift										// [3/2]

			// get the next character, going back to the start at the end of the text
			ldy #0											// [2]
			lda (FSB_runtime_memory.SCRTEXTL),y				// [5]
			cmp #$FF										// [2]
			bne gotchar										// [3/2]
			lda FSB_runtime_memory.SCRSTARTL				// [3]
			sta FSB_runtime_memory.SCRTEXTL					// [3]
			lda FSB_runtime_memory.SCRSTARTH				// [3]
			sta FSB_runtime_memory.SCRTEXTH					// [3]
			lda (FSB_runtime_memory.SCRTEXTL),y				// [5]
gotchar:	inc FSB_runtime_memory.SCRTEXTL					// [5]
			bne pointed										// [3/2]
			inc FSB_runtime_memory.SCRTEXTH					// [5]

			// copy its rows from the font: FONT + code x 8
pointed:	sty FSB_runtime_memory.SCRFONTH					// [3]		.Y = 0
			asl												// [2]
			rol FSB_runtime_memory.SCRFONTH					// [5]
			asl												// [2]
			rol FSB_runtime_memory.SCRFONTH					// [5]
			asl												// [2]
			rol FSB_runtime_memory.SCRFONTH					// [5]
			sta FSB_runtime_memory.SCRFONTL					// [3]
			lda FSB_runtime_memory.SCRFONTH					// [3]
			clc												// [2]
			adc #>FSB_runtime_constants.FONT				// [2]
			sta FSB_runtime_memory.SCRFONTH					// [3]
			ldy #7											// [2]
rowloop:	lda (FSB_runtime_memory.SCRFONTL),y				// [5]
			sta FSB_runtime_memory.SCRROWS,y				// [5]
			dey												// [2]
			bpl rowloop										// [3/2]	loop until done
			lda #8											// [2]
			sta FSB_runtime_memory.SCRBITS					// [3]

shift:		dec FSB_runtime_memory.SCRBITS					// [5]
			inc FSB_runtime_memory.SCRCOUNTL				// [5]
			bne counted										// [3/2]
			inc FSB_runtime_memory.SCRCOUNTH				// [5]
counted:	lda FST_runtime_memory.VIDEOFLG					// [3]
			bne ntsc										// [2/3]
			jmp shift_pal									// [3]
ntsc:		jmp shift_ntsc									// [3]
}


shift_pal:
.pc = * "shift_pal"
{
			ShiftRows(FSB_runtime_constants.PAL_SCROLL_CODE, FST_runtime_constants.PAL_COLUMNS)	// [-]
}


shift_ntsc:
.pc = * "shift_ntsc"
{
			ShiftRows(FSB_runtime_constants.NTSC_SCROLL_CODE, FST_runtime_constants.NTSC_COLUMNS)	// [-]
}
