// Full Screen Text word-wrapping page renderer
// Copyright (C) 2026 8BitGuru <the8bitguru@gmail.com>

.filenamespace FST_page_renderer

// Draw the page text on the screen for the video standard, breaking its lines at spaces to fit the width: 32 columns on PAL and 29 on NTSC
// The text is screen codes with control bytes (see FST_text_constants) for colours, new lines and text that is for one standard only
// => VIDEOFLG Video standard
draw_page:
.pc = * "draw_page"
{
			// clear the screen: four pages and the 160 cells after them
			lda #vic20.screencodes.SPACE					// [2]		get a space
			ldx #0											// [2]		set first cell
clearloop:	sta FST_text_constants.SCREEN,x					// [5]		clear a cell in each page
			sta FST_text_constants.SCREEN + $100,x			// [5]
			sta FST_text_constants.SCREEN + $200,x			// [5]
			sta FST_text_constants.SCREEN + $300,x			// [5]
			inx												// [2]		next cell
			bne clearloop									// [3/2]	loop until the pages are done
			ldx #FST_text_constants.PAL_SHARED_CELLS		// [2]		set cells after the pages
lastloop:	sta FST_text_constants.SCREEN + $3FF,x			// [5]		clear a cell
			dex												// [2]		previous cell
			bne lastloop									// [3/2]	loop until done

			// start at the top left, in white, with text that is for both standards
			stx FST_runtime_memory.PAGEROW					// [3]		.X = 0
			stx FST_runtime_memory.PAGECOL					// [3]
			stx FST_runtime_memory.WORDFLAG					// [3]
			inx												// [2]
			stx FST_runtime_memory.PENHUE					// [3]		white
			inx												// [2]
			stx FST_runtime_memory.SECTION					// [3]		both
			lda #<FST_page_text.PAGE_TEXT					// [2]
			sta FST_runtime_memory.TXTPTRL					// [3]		set text address lo-byte
			lda #>FST_page_text.PAGE_TEXT					// [2]
			sta FST_runtime_memory.TXTPTRH					// [3]		set text address hi-byte
			lda #<FST_text_constants.SCREEN					// [2]
			sta FST_runtime_memory.SCRPTRL					// [3]		set screen row address lo-byte
			lda #>FST_text_constants.SCREEN					// [2]
			sta FST_runtime_memory.SCRPTRH					// [3]		set screen row address hi-byte

			// set the size of the screen and where the colours of its first row go: PAL keeps the top rows' colours in Top_Hues
			lda FST_runtime_memory.VIDEOFLG					// [3]		get video standard
			beq pal											// [2/3]
			lda #FST_runtime_constants.NTSC_COLUMNS			// [2]
			ldx #FST_text_constants.NTSC_ROWS				// [2]
			ldy #>vic20.colour_ram.COLOUR1					// [2]
			sta FST_runtime_memory.PAGEWIDE					// [3]
			lda #<vic20.colour_ram.COLOUR1					// [2]
			beq size										// [3/3]	the lo-byte is zero, so always taken
pal:		lda #FST_runtime_constants.PAL_COLUMNS			// [2]
			ldx #FST_text_constants.PAL_ROWS				// [2]
			ldy #>FST_text_constants.Top_Hues				// [2]
			sta FST_runtime_memory.PAGEWIDE					// [3]
			lda #<FST_text_constants.Top_Hues				// [2]
size:		stx FST_runtime_memory.PAGEHIGH					// [3]		set rows
			sty FST_runtime_memory.HUEPTRH					// [3]		set colour row address hi-byte
			sta FST_runtime_memory.HUEPTRL					// [3]		set colour row address lo-byte

			// take the next byte of the text, which is a character or a control byte
nextbyte:	ldy #0											// [2]
			lda (FST_runtime_memory.TXTPTRL),y				// [5]		get a byte
			inc FST_runtime_memory.TXTPTRL					// [5]		move on to the next
			bne taken										// [3/2]
			inc FST_runtime_memory.TXTPTRH					// [5]
taken:		cmp #FST_text_constants.PAGE_HUE				// [2]		check for a control byte
			bcc character									// [3/2]	place a character
			cmp #FST_text_constants.PAGE_NEWLINE			// [2]
			bcs control										// [2/3]
			and #7											// [2]		get the colour
			sta FST_runtime_memory.PENHUE					// [3]		set it
			bpl nextbyte									// [3/3]	the colour is 0-7, so always taken

control:	cmp #FST_text_constants.PAGE_END				// [2]		check for the end of the page
			beq finished									// [2/3]
			sec												// [2]
			sbc #FST_text_constants.PAGE_PAL				// [2]		get who the text that follows is for (0=PAL, 1=NTSC, 2=both)
			bcc newline										// [2/3]	the byte below PAGE_PAL is PAGE_NEWLINE
			sta FST_runtime_memory.SECTION					// [3]		set it
			bcs nextbyte									// [3/3]	Carry is still set, so always taken
finished:	rts												// [6]

newline:	jsr is_for_us									// [6]		check whether this text is shown
			bne nextbyte									// [2/3]	ignore the new line if it is not
			jsr next_row									// [6]		start a new row
			jmp nextbyte									// [3]

character:	sta FST_runtime_memory.PAGECHAR					// [3]		stash the character
			jsr is_for_us									// [6]		check whether this text is shown
			bne nextbyte									// [2/3]	skip it if it is not
			lda FST_runtime_memory.PAGECHAR					// [3]
			cmp #vic20.screencodes.SPACE					// [2]		check for a space, where a line can be broken
			bne inword										// [3/2]

			// a space ends a word. It takes a cell unless it would start a row or fall off the end of one
			ldx #0											// [2]
			stx FST_runtime_memory.WORDFLAG					// [3]		.X = 0
			ldx FST_runtime_memory.PAGECOL					// [3]		get column
			beq nextbyte									// [2/3]	no space at the start of a row
			cpx FST_runtime_memory.PAGEWIDE					// [3]
			bcs nextbyte									// [2/3]	no space past the end of a row
			inc FST_runtime_memory.PAGECOL					// [5]		leave the cell blank
			bne nextbyte									// [3/3]	the column is 1 or more, so always taken

			// at the start of a word, break the line if the word does not fit
inword:		lda FST_runtime_memory.WORDFLAG					// [3]		check for the start of a word
			bne place										// [3/2]
			inc FST_runtime_memory.WORDFLAG					// [5]		now part-way through one
			jsr word_end									// [6]		get the column that the word would end before
			ldx FST_runtime_memory.PAGECOL					// [3]
			beq place										// [2/3]	a word at the start of a row stays there
			cmp FST_runtime_memory.PAGEWIDE					// [3]		compare the end with the width
			beq place										// [2/3]	it fits exactly
			bcc place										// [3/2]	it fits
			jsr next_row									// [6]		start a new row
			inc FST_runtime_memory.WORDFLAG					// [5]		next_row ended the word, which is still starting

			// place the character, in a new row if this one is full
place:		lda FST_runtime_memory.PAGECOL					// [3]
			cmp FST_runtime_memory.PAGEWIDE					// [3]		check for a full row
			bcc room										// [3/2]
			jsr next_row									// [6]		start a new row
			inc FST_runtime_memory.WORDFLAG					// [5]
room:		lda FST_runtime_memory.PAGEROW					// [3]
			cmp FST_runtime_memory.PAGEHIGH					// [3]		check for the bottom of the screen
			bcs finished									// [2/3]	stop if the page is full
			ldy FST_runtime_memory.PAGECOL					// [3]		get column
			lda FST_runtime_memory.PAGECHAR					// [3]		get character
			cmp #FST_text_constants.HARD_SPACE				// [2]		check for a hard space
			bne glyph										// [3/2]
			lda #vic20.screencodes.SPACE					// [2]		show it as a space
glyph:		sta (FST_runtime_memory.SCRPTRL),y				// [6]		set the character
			lda FST_runtime_memory.PENHUE					// [3]
			sta (FST_runtime_memory.HUEPTRL),y				// [6]		set its colour
			inc FST_runtime_memory.PAGECOL					// [5]		next column
			jmp nextbyte									// [3]
}


// Check whether the text being read is for this video standard
// => SECTION Who the text is for
// <= Z Set if it is shown
is_for_us:
.pc = * "is_for_us"
{
			lda FST_runtime_memory.SECTION					// [3]		get who the text is for
			cmp #2											// [2]		check for both
			beq done										// [2/3]
			cmp FST_runtime_memory.VIDEOFLG					// [3]		check for this standard
done:		rts												// [6]
}


// Find where the word that starts with the character just read would end: the column after its last character
// => PAGECOL Column the word would start in
// => TXTPTRL/H The byte after the word's first character
// <= A Column after the word
word_end:
.pc = * "word_end"
{
			ldx FST_runtime_memory.PAGECOL					// [3]		get column
			inx												// [2]		count the first character
			ldy #0											// [2]		set text index
scanloop:	lda (FST_runtime_memory.TXTPTRL),y				// [5]		get a byte
			iny												// [2]		next byte
			cmp #vic20.screencodes.SPACE					// [2]		a space ends the word
			beq done										// [2/3]
			cmp #FST_text_constants.PAGE_HUE				// [2]		check for a control byte
			bcc count										// [3/2]
			cmp #FST_text_constants.PAGE_HUE + 8			// [2]		a colour is part of the word, but takes no cell
			bcc scanloop									// [2/3]
done:		txa												// [2]
			rts												// [6]
count:		inx												// [2]		count a character
			bne scanloop									// [3/3]	the column is 1 or more, so always taken
}


// Move to the start of the next row. PAL keeps the colours of its top and bottom rows in their buffers, and the rows between in colour memory
// => VIDEOFLG Video standard
next_row:
.pc = * "next_row"
{
			lda #0											// [2]
			sta FST_runtime_memory.PAGECOL					// [3]		first column
			sta FST_runtime_memory.WORDFLAG					// [3]		a new row ends any word
			inc FST_runtime_memory.PAGEROW					// [5]		next row

			// move the screen and colour addresses down a row
			clc												// [2]
			lda FST_runtime_memory.SCRPTRL					// [3]
			adc FST_runtime_memory.PAGEWIDE					// [3]
			sta FST_runtime_memory.SCRPTRL					// [3]
			bcc screendone									// [3/2]
			inc FST_runtime_memory.SCRPTRH					// [5]
			clc												// [2]
screendone:	lda FST_runtime_memory.HUEPTRL					// [3]
			adc FST_runtime_memory.PAGEWIDE					// [3]
			sta FST_runtime_memory.HUEPTRL					// [3]
			bcc huedone										// [3/2]
			inc FST_runtime_memory.HUEPTRH					// [5]

			// on PAL the colours move from Top_Hues to colour memory, and from colour memory to Bottom_Hues
huedone:	lda FST_runtime_memory.VIDEOFLG					// [3]		get video standard
			bne done										// [2/3]	NTSC colours are all in colour memory
			ldy FST_runtime_memory.PAGEROW					// [3]
			cpy #FST_text_constants.PAL_SHARED_ROWS			// [2]		check for the first row after the top rows
			bne bottomtest									// [3/2]
			lda #<(vic20.colour_ram.COLOUR1 + FST_text_constants.PAL_SHARED_CELLS)	// [2]
			ldx #>(vic20.colour_ram.COLOUR1 + FST_text_constants.PAL_SHARED_CELLS)	// [2]
			bne sethue										// [3/3]	the hi-byte is non-zero, so always taken
bottomtest:	cpy #FST_text_constants.PAL_BOTTOM_ROW			// [2]		check for the first of the bottom rows
			bne done										// [3/2]
			lda #<FST_text_constants.Bottom_Hues			// [2]
			ldx #>FST_text_constants.Bottom_Hues			// [2]
sethue:		sta FST_runtime_memory.HUEPTRL					// [3]
			stx FST_runtime_memory.HUEPTRH					// [3]
done:		rts												// [6]
}
