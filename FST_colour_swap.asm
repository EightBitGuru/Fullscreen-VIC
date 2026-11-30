// Full Screen Text PAL colour swaps
// Copyright (C) 2026 8BitGuru <the8bitguru@gmail.com>

.filenamespace FST_colour_swap

// The bottom rows of the PAL screen wrap round colour memory to its start, where the top rows are, so one block of colour memory serves both
.label SHARED_COLOURS   = vic20.colour_ram.COLOUR1      // Colour memory of the top rows and of the bottom rows

// Copy a set of colours to the shared colour memory, from the first cell to the last so that the upper rows are done first, four cells a pass
// (35 bytes, about 1960 cycles with its RTS, which is 49 cycles a pass and under 392 cycles a row)
.macro ShowHues(hues)
{
			ldx #0											// [2]		set first cell
copyloop:
	.for (var cell = 0; cell < 4; cell++)
	{
			lda hues + cell,x								// [4]		get a colour
			sta SHARED_COLOURS + cell,x						// [5]		set it
	}
			inx												// [2]		next four cells
			inx												// [2]
			inx												// [2]
			inx												// [2]
			cpx #FST_text_constants.PAL_SHARED_CELLS		// [2]		check for the last cell
			bne copyloop									// [3/2]	loop until done
			rts												// [6]
}


// Put the top rows' colours in colour memory, which has to be done after the VIC has shown the bottom rows and before it shows each of the top rows
show_top_hues:
.pc = * "show_top_hues"
{
			ShowHues(FST_text_constants.Top_Hues)			// [-]
}


// Put the bottom rows' colours in colour memory, which has to be done after the VIC has shown the top rows and before it shows each of the bottom rows
show_bottom_hues:
.pc = * "show_bottom_hues"
{
			ShowHues(FST_text_constants.Bottom_Hues)		// [-]
}
