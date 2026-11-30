// KickAssembler scripts
// Copyright (C) 2026 8BitGuru <the8bitguru@gmail.com>

// The banner that follows a BASIC line's REM, which hides the line when it is LISTed
// => hidden The characters that LIST prints for the line, which the banner deletes
// => title 22 characters
.macro BasicBanner(hidden,title)
{
        .fill hidden,vic20.screencodes.DELETE  // Message to hide BASIC line when LISTed
        .byte vic20.screencodes.RVSON
        .fill 22,vic20.screencodes.SPACE    // Blank line above the title
        .text title
        .text " (C) 2026  8-BIT GURU "
        .fill 22,vic20.screencodes.SPACE    // Blank line below the copyright
}


// BASIC stub macro for a program that is always loaded at the same address
// A BASIC line, loaded at base, that runs the code at entry with SYS
// entry is a four-digit number, not a label, so that the size of the stub is known in the first pass
.macro BasicStub(base,entry,title)
{
        * = base "stub"
        .word end                           // Line link pointer
        .word 0                             // Line number
        .byte $9e                           // SYS
        .text toIntString(entry,4)          // SYS address (as digits)
        .byte $3a,$8f                       // :REM
        BasicBanner(13,title)
        .byte 0                             // End-of-Line marker
end:    .word 0                             // End-of-Program marker
        .pc = * "stub_end"
}


// BASIC stub macro for a program that may be loaded anywhere
// A BASIC line that runs code at the same place in the program wherever BASIC loads it: SYS PEEK(43)+256*PEEK(44)+offset, where PEEK(43) and PEEK(44)
// are the start of BASIC ($1001 on an unexpanded VIC-20, $0401 with 3K of expansion and $1201 with 8K or more) and the offset is that of the code from base
// base is the address the file is built to load at, which is the start of BASIC on an unexpanded VIC-20
// offset is a three-digit number, not a label, so that the size of the stub is known in the first pass
.macro RelocatableBasicStub(base,offset,title)
{
        * = base "stub"
        .word end                           // Line link pointer
        .word 0                             // Line number
        .byte $9e                           // SYS
        .byte $c2                           // PEEK
        .text "(43)"                        // Start of BASIC lo-byte
        .byte $aa                           // +
        .text "256"
        .byte $ac                           // *
        .byte $c2                           // PEEK
        .text "(44)"                        // Start of BASIC hi-byte
        .byte $aa                           // +
        .text toIntString(offset,3)         // Offset of the code (as digits)
        .byte $3a,$8f                       // :REM
        BasicBanner(34,title)
        .byte 0                             // End-of-Line marker
end:    .word 0                             // End-of-Program marker
        .pc = * "stub_end"
}


// Generate bit7-terminated strings from list
.macro TerminatedStringBlock(list)
{
	.for(var i=0; i<list.size(); i++)
	{
		.var item = list.get(i)
		.var first = item.substring(0, item.size()-1)
		.var last = item.charAt(item.size()-1)
		.text first
		.byte last.number()+$80
	}
}


// Generate address offsets to bit7-terminated strings from list
.macro TerminatedStringOffsets(list,address)
{
	.var itemAddress = address
	.for(var i=0; i<list.size(); i++)
	{
		.byte itemAddress
		.eval itemAddress = itemAddress + list.get(i).size()
	}
}

// Custom OpCode pseudocommands
.pseudocommand hlt													// Halt (JAM/KIL)
{
			.byte $02												// [0]		Kill CPU by breaking internal T-state register
}

.pseudocommand dop operand											// Double-byte NOP (SKB)
{
			.if (operand.getType()==AT_IMMEDIATE)
				.byte $80											// [2]		Skip byte
			.if (operand.getType()==AT_ABSOLUTE)
				.byte $03											// [3]		Skip byte
			.if (operand.getType()==AT_IZEROPAGEX)
				.byte $14											// [4]		Skip byte
}

.pseudocommand isb operand											// Increment and Subtract (INS)
{
			.if (operand.getType()==AT_ABSOLUTE)
				.byte $E7											// [5]		INCremment memory and SBC	ZP
			.if (operand.getType()==AT_IZEROPAGEY)
				.byte $F3											// [8]		INCremment memory and SBC	(ZP),y
			.byte operand.getValue()
}

.pseudocommand zax													// Zero .A and .X
{
			.word $00AB												// [2]		LAX Immediate #$00 (Load .A and .X with zero, unstable with non-zero operands)
}

/*.pseudocommand aac												// AND A and set Carry (ANC)
{
			.byte $0B												// [2]
}
*/

/*.pseudocommand aso												// ASL and OR with .A (SLO)
{
			.byte $07												// [5]
			.byte $17												// [6]
			.byte $0F												// [6]
			.byte $1F												// [7]
			.byte $1B												// [7]
			.byte $03												// [8]
			.byte $13												// [8]
}
*/

/*.pseudocommand axs												// Subtract from .A AND .X (SBX)
{
			.byte $CB												// [2]
}
*/

/*.pseudocommand dcm												// Decrement and CMP .A (DCP)
{
			.byte $C7												// [5]
			.byte $D7												// [6]
			.byte $CF												// [6]
			.byte $DF												// [7]
			.byte $DB												// [7]
			.byte $C3												// [8]
			.byte $D3												// [8]
}
*/

/*.pseudocommand lse												// LSR and OR .A (SRE)
{
			.byte $07												// [5]
			.byte $17												// [6]
			.byte $0F												// [6]
			.byte $1F												// [7]
			.byte $1B												// [7]
			.byte $03												// [8]
			.byte $13												// [8]
}
*/

/*.pseudocommand oal												// OR .A and AND (LXA)
{
			.byte $AB												// [2]
}
*/

/*.pseudocommand xaa												// TXA and AND .A (ANE)
{
			.byte $8B												// [2]
}
*/

/*.pseudocommand xas												// Transfer .A AND .X to .SP (SHS)
{
			.byte $9B												// [2]
}
*/
