// Full Screen Text main program
// Copyright (C) 2026 8BitGuru <the8bitguru@gmail.com>

.filenamespace FST_main_program

// Start the frame timer, which sets up the display and never returns. The loader runs this once it has moved the program to where it was built to run
start:
.pc = * "start"
{
			jmp FST_frame_timer.start_frame_timer			// [3]		start the frame timer
}


// Run in whatever time the display leaves: put your own program here
main_loop:
.pc = * "main_loop"
{
			jmp main_loop									// [3]		loop for ever
}
