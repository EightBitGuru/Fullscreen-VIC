// Full Screen Text frame timer, which Full Screen Bitmap shares
// Copyright (C) 2026 8BitGuru <the8bitguru@gmail.com>

.filenamespace FST_frame_timer

// A VIA timer interrupt that keeps step with the picture. VIA2 timer 1 runs from the same clock as the VIC, so with a period of a whole frame, or a
// whole fraction of one, each IRQ stays at the same place on the screen for ever. The timer is started as raster line 0 begins, so an IRQ comes soon
// after the start of line 0 (and, with two a frame, of the line half way down). It is not exact to the cycle: the CPU finishes the instruction that it
// is on first, so an IRQ can be several cycles later from one frame to the next
//
// The program that the timer is built into supplies these in the FST_hooks namespace, which its root file defines:
//   setup_hook    called once with interrupts off, after the video standard is known
//   frame_hook    called by every IRQ. It ends with RTS, and can use .A, .X and .Y
//   loop_hook     the main program, which never returns
//   PAL_LATCH     the timer latch on PAL: the period less 2
//   NTSC_LATCH    and on NTSC


// Take over the machine's interrupts, find the video standard, set up the program, start the timer and run the main program
// Does not return
start_frame_timer:
.pc = * "start_frame_timer"
{
			sei												// [2]		disable IRQ
			cld												// [2]		clear Decimal flag so that the arithmetic is binary

			// stop the RESTORE key interrupting: it is VIA1's CA1, which VIA1 turns into an NMI that nothing can mask, and the KERNAL's NMI handler would warm start BASIC with RUN/STOP down
			lda #%01111111									// [2]		b7 = clear the bits that are set below, b6-0 = every VIA interrupt
			sta vic20.via1.V1IER							// [4]		disable VIA1 interrupts
			sta vic20.via2.V2IER							// [4]		disable VIA2 interrupts, which are the KERNAL's
			lda #<swallow_nmi								// [2]		get NMI handler address lo-byte, for an NMI from the expansion port
			sta vic20.os_vars.NMIVECL						// [4]		set NMI vector lo-byte
			lda #>swallow_nmi								// [2]
			sta vic20.os_vars.NMIVECH						// [4]		set NMI vector hi-byte
			lda #<service_irq								// [2]		get IRQ handler address lo-byte (the KERNAL's IRQ stub jumps through this vector)
			sta vic20.os_vars.IRQVECL						// [4]		set IRQ vector lo-byte
			lda #>service_irq								// [2]
			sta vic20.os_vars.IRQVECH						// [4]		set IRQ vector hi-byte

			// find the video standard: from line 2, NTSC reaches line 0 again before line 268, which only PAL has
			ldx #0											// [2]		set PAL
			lda #1											// [2]		raster compare value (the register counts lines in twos)
wait2:		cmp vic20.vic.VCRASTER							// [4]		check for raster line 2
			bne wait2										// [3/2]	loop until we hit it
wait268:	lda vic20.vic.VCRASTER							// [4]		get current raster line
			beq ntsc										// [2/3]
			cmp #134										// [2]		look for line 268
			bne wait268										// [3/2]	loop until we find 0 or 268
			beq found										// [3/3]	just matched, so always taken
ntsc:		inx												// [2]		set NTSC
found:		stx FST_runtime_memory.VIDEOFLG					// [3]		set video standard

			jsr FST_hooks.setup_hook						// [6]		set up the program

			// have timer 1 free-run and interrupt, and get its latch for the video standard
			lda #%01000000									// [2]		b7-6 = %01 T1 free-running without PB7 output, b5-0 = T2, shift register and latching off
			sta vic20.via2.V2ACR							// [4]		set VIA2 auxiliary control
			lda #%11000000									// [2]		b7 = set bits, b6 = T1 interrupt
			sta vic20.via2.V2IER							// [4]		enable VIA2 T1 interrupt
			ldx #<FST_hooks.PAL_LATCH						// [2]
			ldy #>FST_hooks.PAL_LATCH						// [2]
			lda FST_runtime_memory.VIDEOFLG					// [3]
			beq latched										// [2/3]
			ldx #<FST_hooks.NTSC_LATCH						// [2]
			ldy #>FST_hooks.NTSC_LATCH						// [2]

			// start the timer as raster line 0 begins (waiting for the counter to leave zero first, because it may be inside its zero window now)
latched:	lda #0											// [2]
waitoff:	cmp vic20.vic.VCRASTER							// [4]
			beq waitoff										// [3/2]	loop while $9004 is zero
waiton:		cmp vic20.vic.VCRASTER							// [4]
			bne waiton										// [3/2]	loop until line 0
			stx vic20.via2.V2T1LL							// [4]		set VIA2 timer #1 lo-latch
			sty vic20.via2.V2T1CH							// [4]		set VIA2 timer #1 hi-counter, which loads the counter, starts it and clears its flag

			cli												// [2]		enable the frame IRQ
			jmp FST_hooks.loop_hook							// [3]		run the main program
}


// The IRQ handler: acknowledge the timer and run the program's frame routine. The KERNAL's IRQ stub has pushed .A, .X and .Y
service_irq:
.pc = * "service_irq"
{
			lda vic20.via2.V2T1CL							// [4]		acknowledge the IRQ
			cld												// [2]		clear Decimal flag, whatever the interrupted code was doing
			jsr FST_hooks.frame_hook						// [6]		run the frame routine
// Fall-through into exit_irq
}


// Leave the IRQ, restoring the registers pushed by the KERNAL IRQ stub
exit_irq:
.pc = * "exit_irq"
{
			// the same sequence as the KERNAL IRQ exit at $EB15
			pla												// [4]		pull .Y
			tay												// [2]
			pla												// [4]		pull .X
			tax												// [2]
			pla												// [4]		pull .A
			rti												// [6]		return to the interrupted code
}


// Return at once from an NMI, which the KERNAL handler passes to the NMI vector
swallow_nmi:
.pc = * "swallow_nmi"
{
			rti												// [6]		return to the interrupted code
}
