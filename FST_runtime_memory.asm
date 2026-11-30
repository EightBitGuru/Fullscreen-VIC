// Full Screen Text runtime RAM labels, of which Full Screen Bitmap shares VIDEOFLG
// Copyright (C) 2026 8BitGuru <the8bitguru@gmail.com>

.filenamespace FST_runtime_memory

// Zero-page - part of the 4-byte unused block at $03-$06 (BASIC USR conversion vectors), set at start-up by the frame timer
.label VIDEOFLG         = $0004     // Video standard (0=PAL, 1=NTSC)

// Zero-page - BASIC working storage, which is free because the program never returns to BASIC (Full Screen Text uses these only while it draws its page)
.label TXTPTRL          = $0005     // Page renderer: next byte of the page text, lo-byte
.label TXTPTRH          = $0006     // Page renderer: next byte of the page text, hi-byte
.label SCRPTRL          = $000B     // Page renderer: screen address of the row, lo-byte
.label SCRPTRH          = $000C     // Page renderer: screen address of the row, hi-byte
.label HUEPTRL          = $000D     // Page renderer: colour address of the row, lo-byte
.label HUEPTRH          = $000E     // Page renderer: colour address of the row, hi-byte
.label PAGEROW          = $000F     // Page renderer: row (0-based)
.label PAGECOL          = $0010     // Page renderer: column (0-based)
.label PAGEWIDE         = $0011     // Page renderer: columns on the screen
.label PAGEHIGH         = $0012     // Page renderer: rows on the screen
.label PENHUE           = $0013     // Page renderer: colour of the characters
.label SECTION          = $0014     // Page renderer: who the text is for (0=PAL, 1=NTSC, 2=both)
.label WORDFLAG         = $0015     // Page renderer: part-way through a word (0=no, !0=yes)
.label PAGECHAR         = $0016     // Page renderer: the character being placed

// Zero-page - 4-byte unused block at $FB-$FE, used only by the loader
.label MOVESRCL         = $00FB     // Loader: address to move the program from, lo-byte
.label MOVESRCH         = $00FC     // Loader: address to move the program from, hi-byte
.label MOVEDSTL         = $00FD     // Loader: address to move the program to, lo-byte
.label MOVEDSTH         = $00FE     // Loader: address to move the program to, hi-byte
