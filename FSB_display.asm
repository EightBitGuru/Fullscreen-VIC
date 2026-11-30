// Full Screen Bitmap display
// Copyright (C) 2026 8BitGuru <the8bitguru@gmail.com>

.filenamespace FSB_display

// Set up a blank bitmap and the window for the video standard. Every cell has its own colour memory, so nothing has to happen during the frame
// => VIDEOFLG Video standard
initialise_display:
.pc = * "initialise_display"
{
			lda #0											// [2]
			sta vic20.vic.VCROWS							// [4]		show no rows while the bitmap is cleared
			sta FSB_runtime_memory.FRAMECNT					// [3]		clear the frame counter
			lda #<no_hook									// [2]
			sta FSB_runtime_memory.Frame_Hook				// [4]		have run_frame call nothing until the program sets the hook
			lda #>no_hook									// [2]
			sta FSB_runtime_memory.Frame_Hook + 1			// [4]
			lda #FST_runtime_constants.SCREEN_BASE			// [2]		get the screen colour
			sta vic20.vic.VCSCRNCO							// [4]		set screen and border colour
			lda #FSB_runtime_constants.SCREEN_ADDRESS		// [2]		get the screen and character addresses
			sta vic20.vic.VCSCRNAD							// [4]		set them

			// copy the settings for the video standard
			ldx #0											// [2]		set settings index
			lda FST_runtime_memory.VIDEOFLG					// [3]		get video standard
			beq copy										// [2/3]	PAL settings come first
			ldx #SETTINGS_SIZE								// [2]		set NTSC settings index
copy:		lda SETTINGS,x									// [4]		get cells across
			sta FSB_runtime_memory.CELLWIDE					// [3]
			lda SETTINGS+1,x								// [4]		get blank pattern code
			sta FSB_runtime_memory.BLANKCODE				// [3]
			lda SETTINGS+2,x								// [4]		get pixels across
			sta FSB_runtime_memory.XLIMIT					// [3]
			lda SETTINGS+3,x								// [4]		get pixel rows lo-byte
			sta FSB_runtime_memory.YLIMITL					// [3]
			lda SETTINGS+4,x								// [4]		get pixel rows hi-byte
			sta FSB_runtime_memory.YLIMITH					// [3]
			txa												// [2]
			pha												// [3]		stash settings index
			jsr FSB_graphics.initialise_bitmap				// [6]		set up the bitmap, blank
			pla												// [4]
			tax												// [2]		restore settings index

			// set the window and show it
			lda SETTINGS+5,x								// [4]		get horizontal origin
			sta vic20.vic.VCSCRNX							// [4]		set it
			lda SETTINGS+6,x								// [4]		get vertical origin
			sta vic20.vic.VCSCRNY							// [4]		set it
			lda FSB_runtime_memory.CELLWIDE					// [3]		get columns (screen address b9 is zero)
			sta vic20.vic.VCCOLS							// [4]		set them
			lda SETTINGS+7,x								// [4]		get rows, with b0 set for cells 16 lines tall
			sta vic20.vic.VCROWS							// [4]		set them
			rts												// [6]
}


// Count the frames, then run the program's frame routine: the display itself has nothing to do. This is in the IRQ, at the top of the frame
// A program's routine is set in Frame_Hook (with interrupts off while its two bytes change). It ends with RTS, can use .A, .X and .Y, and must not
// use zero page that the main program uses
run_frame:
.pc = * "run_frame"
{
			inc FSB_runtime_memory.FRAMECNT					// [5]		count a frame
			jmp (FSB_runtime_memory.Frame_Hook)				// [5]		exit via the program's routine
}


// The frame routine when the program has none
no_hook:
.pc = * "no_hook"
{
			rts												// [6]
}


.label SETTINGS_SIZE    = 8         // Bytes of settings for a video standard

SETTINGS:				// Cells across, blank code, pixels across, pixel rows (word), origins and rows, for PAL then NTSC
.pc = * "SETTINGS"		// 8 bytes each (16 bytes)
.byte FST_runtime_constants.PAL_COLUMNS, FSB_runtime_constants.PAL_BLANK, FSB_runtime_constants.PAL_XLIMIT
.word FSB_runtime_constants.PAL_YLIMIT
.byte FST_runtime_constants.PAL_XORIGIN, FST_runtime_constants.PAL_TOPLINE / 2, (FSB_runtime_constants.PAL_ROWS << 1) | 1
.byte FST_runtime_constants.NTSC_COLUMNS, FSB_runtime_constants.NTSC_BLANK, FSB_runtime_constants.NTSC_XLIMIT
.word FSB_runtime_constants.NTSC_YLIMIT
.byte FST_runtime_constants.NTSC_XORIGIN, FST_runtime_constants.NTSC_TOPLINE / 2, (FSB_runtime_constants.NTSC_ROWS << 1) | 1
.errorif * - SETTINGS != 2 * SETTINGS_SIZE, "SETTINGS rows are not SETTINGS_SIZE bytes"
