// Full Screen Bitmap demo main program
// Copyright (C) 2026 8BitGuru <the8bitguru@gmail.com>

.filenamespace FSB_demo

// The demo: a frame around the very edge of the screen made of 8 patterns that its cells share, with colours running around it; a wireframe shape
// spinning in the drawing window; and a message scrolling across the whole width. The frame and the scroller move from the IRQ, at a steady rate,
// while the main program draws the shape as fast as it can

// Start the frame timer, which sets up the display and never returns. The BASIC line runs this, so it has to be first
start:
.pc = * "start"
{
			jmp FST_frame_timer.start_frame_timer			// [3]		start the frame timer
}


// Set up the demo and run it, once the display is set up: put your own program here
main_loop:
.pc = * "main_loop"
{
			jsr set_up										// [6]		set up the screen
animloop:	jsr animate										// [6]		draw and show one picture of the shape
			jmp animloop									// [3]		loop for ever
}


// Set up the demo's frame, title, scroller and window, and start the parts that move from the IRQ
set_up:
.pc = * "set_up"
{
			// copy the layout for the video standard
			ldx #0											// [2]
			ldy #0											// [2]
			lda FST_runtime_memory.VIDEOFLG					// [3]
			beq copyloop									// [2/3]
			ldy #FSB_runtime_constants.LAYOUT_SIZE			// [2]
copyloop:	lda FSB_demo_data.LAYOUTS,y						// [4]
			sta FSB_runtime_memory.DEMOPARM,x				// [4]
			iny												// [2]
			inx												// [2]
			cpx #FSB_runtime_constants.LAYOUT_SIZE			// [2]
			bne copyloop									// [3/2]	loop until done

			jsr set_frame									// [6]		make the frame's patterns and put them around the screen

			// the scroller's cells: a run of patterns, in white, across a whole row
			lda FSB_runtime_memory.CELLWIDE					// [3]
			jsr FSB_graphics.reserve_codes					// [6]		take them: the first is PAL_SCROLL_CODE or NTSC_SCROLL_CODE
			jsr set_scroll_row								// [6]

			// the window and its two buffers
			ldx FSB_runtime_memory.DEMOPARM + FSB_runtime_constants.LAYOUT_WINCOL	// [3]
			ldy FSB_runtime_memory.DEMOPARM + FSB_runtime_constants.LAYOUT_WINROW	// [3]
			lda FSB_runtime_memory.DEMOPARM + FSB_runtime_constants.LAYOUT_FLIP	// [3]
			jsr FSB_window.window_open						// [6]

			// the title, which takes a pattern for each of its letters
			lda #1											// [2]		white
			sta FSB_runtime_memory.PENHUE					// [3]
			sta FSB_runtime_memory.LETSCALE					// [3]		single size
			lda #<FSB_demo_data.TITLE						// [2]
			sta FSB_runtime_memory.STRPTRL					// [3]
			lda #>FSB_demo_data.TITLE						// [2]
			sta FSB_runtime_memory.STRPTRH					// [3]
			lda FSB_runtime_memory.DEMOPARM + FSB_runtime_constants.LAYOUT_TITLEX	// [3]
			sta FSB_runtime_memory.LETX						// [3]
			lda #FSB_demo_data.TITLE_Y						// [2]
			sta FSB_runtime_memory.LETYL					// [3]
			lda #0											// [2]
			sta FSB_runtime_memory.LETYH					// [3]
			jsr FSB_lettering.draw_string					// [6]

			// start the shapes
			lda #0											// [2]
			sta FSB_runtime_memory.SHAPE					// [3]
			sta FSB_runtime_memory.ANGLE					// [3]
			sta FSB_runtime_memory.SHOWNFOR					// [3]
			sta FSB_runtime_memory.CHASEPHASE				// [3]

			// start the scroller, and hook the moving parts into the IRQ
			lda #<FSB_demo_data.SCROLL_TEXT					// [2]
			ldx #>FSB_demo_data.SCROLL_TEXT					// [2]
			jsr FSB_scroller.scroll_open					// [6]
			sei												// [2]		the hook's two bytes have to change together
			lda #<move_frame								// [2]
			sta FSB_runtime_memory.Frame_Hook				// [4]
			lda #>move_frame								// [2]
			sta FSB_runtime_memory.Frame_Hook + 1			// [4]
			cli												// [2]
			rts												// [6]
}


// Take the frame's 8 patterns, fill them, and show them around the edge of the screen, as the tables of the frame's cells have it
set_frame:
.pc = * "set_frame"
{
			lda #FSB_runtime_constants.TILE_COUNT			// [2]
			jsr FSB_graphics.reserve_codes					// [6]		take the tiles' patterns, which follow the blank one
			sta FSB_runtime_memory.TILEBASE					// [3]
			jsr FSB_graphics.pattern_address				// [6]
			lda FSB_runtime_memory.DEMOPARM + FSB_runtime_constants.LAYOUT_TILES	// [3]
			sta FSB_runtime_memory.TILEPTRL					// [3]
			lda FSB_runtime_memory.DEMOPARM + FSB_runtime_constants.LAYOUT_TILES + 1	// [3]
			sta FSB_runtime_memory.TILEPTRH					// [3]
			ldy #0											// [2]
tileloop:	lda (FSB_runtime_memory.TILEPTRL),y				// [5]		copy the 8 tiles, which are 128 bytes and follow each other
			sta (FSB_runtime_memory.PATPTRL),y				// [6]
			iny												// [2]
			cpy #FSB_runtime_constants.TILE_COUNT * 16		// [2]
			bne tileloop									// [3/2]	loop until done

			// put a tile in each of the frame's cells, from the last to the first
			ldx FSB_runtime_memory.DEMOPARM + FSB_runtime_constants.LAYOUT_COUNT	// [3]
cellloop:	txa												// [2]
			tay												// [2]
			dey												// [2]		.Y = cell index
			lda (FSB_runtime_memory.DEMOPARM + FSB_runtime_constants.LAYOUT_CELLSL),y	// [5]
			sta FSB_runtime_memory.CELLADRL					// [3]
			lda (FSB_runtime_memory.DEMOPARM + FSB_runtime_constants.LAYOUT_CELLSH),y	// [5]
			sta FSB_runtime_memory.CELLADRH					// [3]
			lda (FSB_runtime_memory.DEMOPARM + FSB_runtime_constants.LAYOUT_SHAPES),y	// [5]	get the cell's tile
			clc												// [2]
			adc FSB_runtime_memory.TILEBASE					// [3]
			ldy #0											// [2]
			sta (FSB_runtime_memory.CELLADRL),y				// [6]		show it
			dex												// [2]
			bne cellloop									// [3/2]	loop until done
			rts												// [6]
}


// Give the scroller's row of cells their codes and colour, and clear their patterns
// => A First code
set_scroll_row:
.pc = * "set_scroll_row"
{
			pha												// [3]
			ldx FSB_runtime_memory.DEMOPARM + FSB_runtime_constants.LAYOUT_SCROLLROW	// [3]
			lda FSB_runtime_memory.Row_Cells_Lo,x			// [4]
			sta FSB_runtime_memory.CELLADRL					// [3]
			lda FSB_runtime_memory.Row_Cells_Hi,x			// [4]
			sta FSB_runtime_memory.CELLADRH					// [3]
			pla												// [4]
			tax												// [2]		.X = code
			ldy #0											// [2]
cellloop:	txa												// [2]
			sta (FSB_runtime_memory.CELLADRL),y				// [6]		show the pattern
			jsr FSB_graphics.pattern_address				// [6]
			tya												// [2]
			pha												// [3]		stash the column
			ldy #15											// [2]
			lda #0											// [2]
clearloop:	sta (FSB_runtime_memory.PATPTRL),y				// [6]		clear the pattern
			dey												// [2]
			bpl clearloop									// [3/2]	loop until done
			pla												// [4]
			tay												// [2]
			lda FSB_runtime_memory.CELLADRH					// [3]
			pha												// [3]
			clc												// [2]
			adc #FSB_runtime_constants.COLOUR_OFFSET		// [2]
			sta FSB_runtime_memory.CELLADRH					// [3]
			lda #1											// [2]		white
			sta (FSB_runtime_memory.CELLADRL),y				// [6]
			pla												// [4]
			sta FSB_runtime_memory.CELLADRH					// [3]
			inx												// [2]		next code
			iny												// [2]		next column
			cpy FSB_runtime_memory.CELLWIDE					// [3]
			bne cellloop									// [3/2]	loop until the row is done
			rts												// [6]
}


// Draw the next picture of the spinning shape and show it. Each shape spins for SHAPE_PICTURES pictures, then the next takes over
animate:
.pc = * "animate"
{
			jsr FSB_window.window_begin						// [6]		start a blank picture

			// find the shape's edges and the vertices for this step of the spin
			ldx FSB_runtime_memory.SHAPE					// [3]
			lda FSB_demo_data.EDGE_LISTS.lo,x				// [4]
			sta FSB_runtime_memory.EDGEPTRL					// [3]
			lda FSB_demo_data.EDGE_LISTS.hi,x				// [4]
			sta FSB_runtime_memory.EDGEPTRH					// [3]
			txa												// [2]		each shape has a table of 64 steps
			asl												// [2]
			asl												// [2]
			asl												// [2]
			asl												// [2]
			asl												// [2]
			asl												// [2]
			clc												// [2]
			adc FSB_runtime_memory.ANGLE					// [3]
			tax												// [2]
			lda FSB_demo_data.STEPS.lo,x					// [4]
			sta FSB_runtime_memory.VERTPTRL					// [3]
			lda FSB_demo_data.STEPS.hi,x					// [4]
			sta FSB_runtime_memory.VERTPTRH					// [3]

			// draw a line for each edge: an edge is the offsets of its two vertices
			lda #0											// [2]
			sta FSB_runtime_memory.EDGEIDX					// [3]
edgeloop:	ldy FSB_runtime_memory.EDGEIDX					// [3]
			lda (FSB_runtime_memory.EDGEPTRL),y				// [5]
			bmi drawn										// [2/3]	the list ends with $FF
			tax												// [2]		first vertex
			iny												// [2]
			lda (FSB_runtime_memory.EDGEPTRL),y				// [5]
			iny												// [2]
			sty FSB_runtime_memory.EDGEIDX					// [3]
			pha												// [3]		second vertex
			txa												// [2]
			tay												// [2]
			lda (FSB_runtime_memory.VERTPTRL),y				// [5]
			sta FSB_runtime_memory.LINEX0					// [3]
			iny												// [2]
			lda (FSB_runtime_memory.VERTPTRL),y				// [5]
			sta FSB_runtime_memory.LINEY0					// [3]
			pla												// [4]
			tay												// [2]
			lda (FSB_runtime_memory.VERTPTRL),y				// [5]
			sta FSB_runtime_memory.LINEX1					// [3]
			iny												// [2]
			lda (FSB_runtime_memory.VERTPTRL),y				// [5]
			sta FSB_runtime_memory.LINEY1					// [3]
			jsr FSB_window.window_line						// [6]
			jmp edgeloop									// [3]

drawn:		jsr FSB_window.window_flip						// [6]		show the picture

			// a new shape takes its colour with its first picture
			lda FSB_runtime_memory.SHOWNFOR					// [3]
			bne turn										// [3/2]
			ldx FSB_runtime_memory.SHAPE					// [3]
			lda FSB_demo_data.SHAPE_HUES,x					// [4]
			jsr FSB_window.window_colour					// [6]

turn:		lda FSB_runtime_memory.ANGLE					// [3]
			clc												// [2]
			adc #1											// [2]
			and #FSB_demo_data.SPIN_STEPS - 1				// [2]
			sta FSB_runtime_memory.ANGLE					// [3]
			inc FSB_runtime_memory.SHOWNFOR					// [5]
			lda FSB_runtime_memory.SHOWNFOR					// [3]
			cmp #FSB_demo_data.SHAPE_PICTURES				// [2]
			bne done										// [3/2]
			lda #0											// [2]
			sta FSB_runtime_memory.SHOWNFOR					// [3]
			inc FSB_runtime_memory.SHAPE					// [5]
			lda FSB_runtime_memory.SHAPE					// [3]
			cmp #FSB_demo_data.SHAPE_COUNT					// [2]
			bne done										// [3/2]
			lda #0											// [2]
			sta FSB_runtime_memory.SHAPE					// [3]
done:		rts												// [6]
}


// The demo's frame routine, which runs in the IRQ: scroll the message a pixel, and every fourth frame move the colours on around the frame
move_frame:
.pc = * "move_frame"
{
			jsr FSB_scroller.scroll_step					// [6]
			lda FSB_runtime_memory.FRAMECNT					// [3]
			and #3											// [2]
			bne done										// [3/2]
			inc FSB_runtime_memory.CHASEPHASE				// [5]

			// colour each of the frame's cells, whose colour memory is a fixed distance from its place on the screen
			lda FSB_runtime_memory.DEMOPARM + FSB_runtime_constants.LAYOUT_COUNT	// [3]
			sta FSB_runtime_memory.CHASEIDX					// [3]		count down through the cells
cellloop:	ldy FSB_runtime_memory.CHASEIDX					// [3]
			dey												// [2]		.Y = cell index
			lda (FSB_runtime_memory.DEMOPARM + FSB_runtime_constants.LAYOUT_CELLSL),y	// [5]
			sta FSB_runtime_memory.CHASEPTRL				// [3]
			lda (FSB_runtime_memory.DEMOPARM + FSB_runtime_constants.LAYOUT_CELLSH),y	// [5]
			clc												// [2]
			adc #FSB_runtime_constants.COLOUR_OFFSET		// [2]
			sta FSB_runtime_memory.CHASEPTRH				// [3]
			tya												// [2]
			clc												// [2]
			adc FSB_runtime_memory.CHASEPHASE				// [3]
			lsr												// [2]		two cells to a colour
			and #7											// [2]
			tax												// [2]
			lda FSB_demo_data.CHASE_HUES,x					// [4]
			ldy #0											// [2]
			sta (FSB_runtime_memory.CHASEPTRL),y			// [6]
			dec FSB_runtime_memory.CHASEIDX					// [5]
			bne cellloop									// [3/2]	loop until done
done:		rts												// [6]
}
