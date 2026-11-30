// Full Screen Bitmap for VIC-20
// Copyright (C) 2026 8BitGuru <the8bitguru@gmail.com>

// Full Screen Bitmap shares the Full Screen Text frame timer and window shapes, and has its own display, drawing routines and demo

.import source "kickass_scripts.asm"					// KickAssembler scripts
.import source "vic20_system_constants.asm"				// VIC-20 system constants
.import source "vic20_system_memory.asm"				// VIC-20 system memory labels

.import source "FST_runtime_memory.asm"					// Runtime memory labels shared with Full Screen Text
.import source "FST_runtime_constants.asm"				// Video constants and window shapes
.import source "FSB_runtime_memory.asm"					// Bitmap runtime memory labels
.import source "FSB_runtime_constants.asm"				// Bitmap constants and memory map

// What the frame timer calls, and its periods: one IRQ a frame
.namespace FST_hooks
{
	.label setup_hook = FSB_display.initialise_display
	.label frame_hook = FSB_display.run_frame
	.label loop_hook  = FSB_demo.main_loop
	.label PAL_LATCH  = FST_runtime_constants.PAL_FRAME - 2
	.label NTSC_LATCH = FST_runtime_constants.NTSC_FRAME - 2
}

.file [name="fsb.prg", segments="FSB"]

.segment FSB []
BasicStub(FSB_runtime_constants.PROGRAM_BASE,FSB_runtime_constants.CODE_BASE,"  FULL SCREEN BITMAP  ")	// Built for an 8K expansion or more

// Everything from here to CODE_BASE is zero in the file: it is the bitmap, which the program clears when it starts
.pc = FSB_runtime_constants.CODE_BASE "program"
code:
.import source "FSB_demo.asm"							// Demo main program, whose start the BASIC stub runs (it has to be first)
.import source "FST_frame_timer.asm"					// Frame timer
.import source "FSB_display.asm"						// Display setup and the frame routine
.import source "FSB_graphics.asm"						// Bitmap clearing and pixel plotting
.import source "FSB_lettering.asm"						// Lettering drawn into the bitmap
.import source "FSB_window.asm"							// Double-buffered drawing window with line drawing
.import source "FSB_scroller.asm"						// Full-width smooth scroller

data:
.import source "FSB_demo_data.asm"						// Demo shapes and captions
code_end:

.errorif FSB_demo.start != FSB_runtime_constants.CODE_BASE, "FSB_demo.start must be at CODE_BASE, which the BASIC line runs"
.errorif code_end > FSB_runtime_constants.Window_Map, "The program runs into the window's buffers: it is " + [code_end - FSB_runtime_constants.Window_Map] + " bytes too long"

.print "CODE BYTES: " + [data - code]
.print "DATA BYTES: " + [code_end - data]
.print "SPARE IN BLK1: " + [FSB_runtime_constants.Window_Map - code_end]
