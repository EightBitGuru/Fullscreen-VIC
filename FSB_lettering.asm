// Full Screen Bitmap lettering
// Copyright (C) 2026 8BitGuru <the8bitguru@gmail.com>

.filenamespace FSB_lettering

// Draw a string into the bitmap, in the upper and lower case ROM characters
// => STRPTRL/H Screen codes, ending with $FF
// => LETX Pixel column of the left edge, which is left at the column after the string
// => LETYL/H Pixel row of the top
// => LETSCALE Size (1=8 x 8 pixels, 2=16 x 16)
// => PENHUE Colour
// Destroys .A, .X and .Y
draw_string:
.pc = * "draw_string"
{
			lda #0											// [2]
			sta FSB_runtime_memory.STRIDX					// [3]		set first character
charloop:	ldy FSB_runtime_memory.STRIDX					// [3]
			lda (FSB_runtime_memory.STRPTRL),y				// [5]		get a character
			cmp #$FF										// [2]		check for the end
			beq done										// [2/3]
			jsr draw_letter									// [6]		draw it

			// move on a character
			lda #8											// [2]		get the width of a letter
			ldx FSB_runtime_memory.LETSCALE					// [3]
			dex												// [2]
			beq advance										// [3/2]
			asl												// [2]		double letters are twice as wide
advance:	clc												// [2]
			adc FSB_runtime_memory.LETX						// [3]
			sta FSB_runtime_memory.LETX						// [3]
			inc FSB_runtime_memory.STRIDX					// [5]		next character
			bne charloop									// [3/3]	strings are under 256 characters, so always taken
done:		rts												// [6]
}


// Draw one character into the bitmap, a pixel (or, doubled, four pixels) at a time
// => A Screen code
// => LETX Pixel column of the left edge. The letter must not run past column 255
// => LETYL/H Pixel row of the top
// => LETSCALE Size (1 or 2)
// => PENHUE Colour
// Destroys .A, .X and .Y
draw_letter:
.pc = * "draw_letter"
{
			// point at the letter in the font: FONT + code x 8
			ldx #0											// [2]
			stx FSB_runtime_memory.FONTPTRH					// [3]
			asl												// [2]		multiply by eight
			rol FSB_runtime_memory.FONTPTRH					// [5]
			asl												// [2]
			rol FSB_runtime_memory.FONTPTRH					// [5]
			asl												// [2]
			rol FSB_runtime_memory.FONTPTRH					// [5]
			sta FSB_runtime_memory.FONTPTRL					// [3]
			lda FSB_runtime_memory.FONTPTRH					// [3]
			clc												// [2]
			adc #>FSB_runtime_constants.FONT				// [2]		add the font's page (which starts a page)
			sta FSB_runtime_memory.FONTPTRH					// [3]

			stx FSB_runtime_memory.LETROW					// [3]		.X = 0
rowloop:	ldy FSB_runtime_memory.LETROW					// [3]
			lda (FSB_runtime_memory.FONTPTRL),y				// [5]		get a row of the letter
			sta FSB_runtime_memory.LETBITS					// [3]
			lda #0											// [2]
			sta FSB_runtime_memory.LETBIT					// [3]		set first column
bitloop:	asl FSB_runtime_memory.LETBITS					// [5]		get the next pixel in Carry
			bcc nextbit										// [2/3]

			// work out where the pixel goes: LETX + column x scale, LETY + row x scale
			lda FSB_runtime_memory.LETBIT					// [3]
			jsr scaled										// [6]
			clc												// [2]
			adc FSB_runtime_memory.LETX						// [3]
			sta FSB_runtime_memory.PLOTX					// [3]
			lda FSB_runtime_memory.LETROW					// [3]
			jsr scaled										// [6]
			clc												// [2]
			adc FSB_runtime_memory.LETYL					// [3]
			sta FSB_runtime_memory.PLOTYL					// [3]
			lda FSB_runtime_memory.LETYH					// [3]
			adc #0											// [2]
			sta FSB_runtime_memory.PLOTYH					// [3]
			jsr FSB_graphics.plot_pixel						// [6]
			lda FSB_runtime_memory.LETSCALE					// [3]
			cmp #2											// [2]		check for double size
			bne nextbit										// [3/2]
			jsr double_pixel								// [6]		plot the other three pixels

nextbit:	inc FSB_runtime_memory.LETBIT					// [5]		next column
			lda FSB_runtime_memory.LETBIT					// [3]
			cmp #8											// [2]
			bne bitloop										// [3/2]	loop until the row is done
			inc FSB_runtime_memory.LETROW					// [5]		next row
			lda FSB_runtime_memory.LETROW					// [3]
			cmp #8											// [2]
			bne rowloop										// [3/2]	loop until the letter is done
			rts												// [6]
}


// Multiply .A by the letter scale
// => A Number
// <= A Number x LETSCALE
scaled:
.pc = * "scaled"
{
			ldx FSB_runtime_memory.LETSCALE					// [3]
			dex												// [2]
			beq done										// [3/2]
			asl												// [2]
done:		rts												// [6]
}


// Plot the three pixels that, with the one just plotted, make a pixel of a double-size letter
// => PLOTX, PLOTYL/H The top left pixel, which are left at the bottom left
double_pixel:
.pc = * "double_pixel"
{
			inc FSB_runtime_memory.PLOTX					// [5]		right
			jsr FSB_graphics.plot_pixel						// [6]
			inc FSB_runtime_memory.PLOTYL					// [5]		down
			bne below										// [3/2]
			inc FSB_runtime_memory.PLOTYH					// [5]
below:		jsr FSB_graphics.plot_pixel						// [6]
			dec FSB_runtime_memory.PLOTX					// [5]		left
			jmp FSB_graphics.plot_pixel						// [3]		exit via plot_pixel
}
