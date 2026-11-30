// Full Screen Text display
// Copyright (C) 2026 8BitGuru <the8bitguru@gmail.com>

.filenamespace FST_display

// Draw the page and set up the window for the video standard. NTSC is complete when this returns; PAL shows no rows until run_frame is swapping the
// colours
// => VIDEOFLG Video standard
initialise_display:
.pc = * "initialise_display"
{
			lda #0											// [2]
			sta vic20.vic.VCROWS							// [4]		show no rows while the page is drawn
			lda #FST_runtime_constants.SCREEN_BASE			// [2]		get the screen colour
			sta vic20.vic.VCSCRNCO							// [4]		set screen and border colour
			lda #FST_text_constants.SCREEN_ADDRESS			// [2]		get the screen address b13-10 and the upper and lower case characters
			sta vic20.vic.VCSCRNAD							// [4]		set them
			jsr FST_page_renderer.draw_page					// [6]		draw the page

			// set the window, which starts in the same way for both standards apart from its place and width
			ldx #FST_runtime_constants.PAL_XORIGIN			// [2]		get the PAL horizontal origin
			ldy #FST_runtime_constants.PAL_TOPLINE / 2		// [2]		get the PAL vertical origin
			lda FST_runtime_memory.VIDEOFLG					// [3]		get video standard
			beq origin										// [2/3]	keep the PAL origin on PAL
			ldx #FST_runtime_constants.NTSC_XORIGIN			// [2]		get the NTSC horizontal origin
			ldy #FST_runtime_constants.NTSC_TOPLINE / 2		// [2]		get the NTSC vertical origin
origin:		stx vic20.vic.VCSCRNX							// [4]		set horizontal origin
			sty vic20.vic.VCSCRNY							// [4]		set vertical origin
			lda #(((FST_text_constants.SCREEN >> 9) & 1) << 7)	// [2]	get the screen address b9
			ora FST_runtime_memory.PAGEWIDE					// [3]		add the columns, which draw_page set
			sta vic20.vic.VCCOLS							// [4]		set them

			// NTSC shows its rows now; PAL leaves them for run_frame
			lda FST_runtime_memory.VIDEOFLG					// [3]		get video standard
			beq done										// [2/3]	leave the rows on PAL
			lda #FST_text_constants.NTSC_ROWS << 1			// [2]		get the rows (b0 = 0, characters 8 lines tall)
			sta vic20.vic.VCROWS							// [4]		set them
done:		rts												// [6]
}


// Do the display's work for an IRQ, which on PAL comes twice a frame: at raster line 0, put back the top rows' colours; at the middle line, put in the
// bottom rows'. Only the raster line matters, not the cycle: each swap has many lines to spare. NTSC has nothing to do
// => VIDEOFLG Video standard
run_frame:
.pc = * "run_frame"
{
			lda FST_runtime_memory.VIDEOFLG					// [3]		get video standard
			beq pal											// [3/2]	swap colours on PAL
			rts												// [6]		the NTSC screen needs nothing

pal:		lda vic20.vic.VCRASTER							// [4]		get raster line (b8-1)
			cmp #FST_text_constants.PAL_MIDDLE_TEST			// [2]		check which IRQ this is
			bcs middle										// [2/3]	do the middle IRQ's swap

			// top IRQ: show the rows, and put back the top rows' colours
			lda #FST_text_constants.PAL_ROWS << 1			// [2]		get the rows (b0 = 0, characters 8 lines tall)
			sta vic20.vic.VCROWS							// [4]		set them, which the VIC takes up at the next frame
			jmp FST_colour_swap.show_top_hues				// [3]		exit via the swap to the top rows' colours

middle:		jmp FST_colour_swap.show_bottom_hues			// [3]		exit via the swap to the bottom rows' colours
}
