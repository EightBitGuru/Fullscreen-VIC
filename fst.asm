// Full Screen Text for VIC-20
// Copyright (C) 2026 8BitGuru <the8bitguru@gmail.com>

.import source "kickass_scripts.asm"					// KickAssembler scripts
.import source "vic20_system_constants.asm"				// VIC-20 system constants
.import source "vic20_system_memory.asm"				// VIC-20 system memory labels

.import source "FST_runtime_memory.asm"					// Runtime memory labels
.import source "FST_runtime_constants.asm"				// Video constants and window shapes
.import source "FST_text_constants.asm"					// Text display constants and memory map

// What the frame timer calls, and its periods: two IRQs a frame on PAL, for the colour swaps, and one on NTSC
.namespace FST_hooks
{
	.label setup_hook = FST_display.initialise_display
	.label frame_hook = FST_display.run_frame
	.label loop_hook  = FST_main_program.main_loop
	.label PAL_LATCH  = FST_text_constants.PAL_HALF_LATCH
	.label NTSC_LATCH = FST_runtime_constants.NTSC_FRAME - 2
}

.file [name="fst.prg", segments="FST"]

.label LOADER_OFFSET = 152							// Offset of the loader from the start of the file, which the BASIC line adds to the start of BASIC (checked below)

.segment FST []
RelocatableBasicStub(FST_text_constants.PROGRAM_BASE,LOADER_OFFSET,"   FULL SCREEN TEXT   ")	// Built for an unexpanded VIC-20, and the BASIC line finds the loader wherever BASIC is loaded

data:
code:
.import source "FST_loader.asm"							// Loader, which moves the program to where it was built to run (first, so that its offset does not depend on the code after it)
.import source "FST_main_program.asm"					// Main program
.import source "FST_frame_timer.asm"					// Frame timer
.import source "FST_display.asm"						// Display setup and the frame routine
.import source "FST_colour_swap.asm"					// PAL colour swaps
.import source "FST_page_renderer.asm"					// Word-wrapping page renderer
.import source "FST_page_text.asm"						// The text of the page
code_end:

.errorif code_end > FST_text_constants.SCREEN, "The program runs into the screen: it is " + [code_end - FST_text_constants.SCREEN] + " bytes too long"
.errorif FST_loader.move_program - [FST_text_constants.PROGRAM_BASE] != LOADER_OFFSET, "Set LOADER_OFFSET in fst.asm to " + [FST_loader.move_program - FST_text_constants.PROGRAM_BASE]
.errorif [FST_loader.copier_end - FST_loader.copier_image] > 128, "The copier is too long for the loader's copy loop"
.errorif floor([code_end - data] / 256) == 0, "The program is under a page, which the copier's page count does not allow"

.print "PROGRAM: " + [code_end - FST_text_constants.PROGRAM_BASE] + " bytes, " + [FST_text_constants.SCREEN - code_end] + " spare below the screen"
.print "PAGE TEXT: " + [FST_page_text.PAGE_TEXT_END - FST_page_text.PAGE_TEXT] + " bytes"
