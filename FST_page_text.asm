// Full Screen Text page text
// Copyright (C) 2026 8BitGuru <the8bitguru@gmail.com>

.filenamespace FST_page_text

.encoding "screencode_mixed"

// Colours of the characters that follow
.macro White()
{
.byte FST_text_constants.PAGE_HUE + 1
}
.macro Red()
{
.byte FST_text_constants.PAGE_HUE + 2
}
.macro Cyan()
{
.byte FST_text_constants.PAGE_HUE + 3
}
.macro Purple()
{
.byte FST_text_constants.PAGE_HUE + 4
}
.macro Green()
{
.byte FST_text_constants.PAGE_HUE + 5
}
.macro Yellow()
{
.byte FST_text_constants.PAGE_HUE + 7
}


// The page: PAL (32 x 37) shows the text for both and for PAL, and NTSC (29 x 32) the text for both and for NTSC. NTSC fills its screen exactly, and
// PAL has a blank first row and leaves its last, which is mostly off the picture
PAGE_TEXT:				// Screen codes and control bytes, ending with PAGE_END
.pc = * "PAGE_TEXT"		// (size in the build output)

// title, centred: the PAL screen is three columns wider, so its lines take more hard spaces (two for the title, one for the line below)
.byte FST_text_constants.PAGE_PAL, FST_text_constants.PAGE_NEWLINE, FST_text_constants.PAGE_BOTH
.fill 6, FST_text_constants.HARD_SPACE
.byte FST_text_constants.PAGE_PAL, FST_text_constants.HARD_SPACE, FST_text_constants.HARD_SPACE, FST_text_constants.PAGE_BOTH
Yellow()
.text "THE VIC-20 STORY"
.byte FST_text_constants.PAGE_NEWLINE
.fill 4, FST_text_constants.HARD_SPACE
.byte FST_text_constants.PAGE_PAL, FST_text_constants.HARD_SPACE, FST_text_constants.PAGE_BOTH
Cyan()
.text "The Friendly Computer"
.byte FST_text_constants.PAGE_NEWLINE, FST_text_constants.PAGE_NEWLINE

White()
.text "Commodore first showed this "
.byte FST_text_constants.PAGE_PAL
.text "small "
.byte FST_text_constants.PAGE_BOTH
.text "colour computer in Japan in 1980, as the "
Yellow()
.text "VIC-1001"
White()
.text ". Most of the world came to know it as the "
Yellow()
.text "VIC-20"
White()
.text "."
.byte FST_text_constants.PAGE_PAL
.text " In Germany it was sold as the "
Yellow()
.text "VC-20"
White()
.text "."
.byte FST_text_constants.PAGE_BOTH, FST_text_constants.PAGE_NEWLINE, FST_text_constants.PAGE_NEWLINE

.text "It cost "
.byte FST_text_constants.PAGE_PAL
.text "less than "
.byte FST_text_constants.PAGE_NTSC
.text "under "
.byte FST_text_constants.PAGE_BOTH
.text "300 dollars, and "
.byte FST_text_constants.PAGE_PAL
.text "it "
.byte FST_text_constants.PAGE_BOTH
.text "was the first computer ever to sell a million."
.byte FST_text_constants.PAGE_PAL
.text " Jack Tramiel, who ran Commodore, wanted "
Cyan()
.text "computers for the masses, not the classes"
White()
.text "."
.byte FST_text_constants.PAGE_BOTH, FST_text_constants.PAGE_NEWLINE, FST_text_constants.PAGE_NEWLINE

.text "Inside are a "
Green()
.text "6502"
White()
.text " processor, running at about one megahertz, and "
Green()
.text "5K"
White()
.text " of memory, with just "
Green()
.text "3583 bytes"
White()
.text " free for BASIC."
.byte FST_text_constants.PAGE_NEWLINE, FST_text_constants.PAGE_NEWLINE

.text "Switched on, it shows 22 columns by 23 rows inside a wide border. But that border is only a habit. The "
Purple()
.text "video chip"
White()
.text " can be told to draw a much bigger picture."
.byte FST_text_constants.PAGE_NEWLINE, FST_text_constants.PAGE_NEWLINE

.byte FST_text_constants.PAGE_PAL
.text "This is a "
Cyan()
.text "PAL"
White()
.text " page: 32 columns by 37 rows, or 1184 characters. Colour memory holds only 1024, so a few colours are changed twice while each frame is drawn."

.byte FST_text_constants.PAGE_NTSC
.text "This is an "
Cyan()
.text "NTSC"
White()
.text " page: 29 columns by 32 rows, or 928 characters, each with a colour of its own."

.byte FST_text_constants.PAGE_BOTH, FST_text_constants.PAGE_NEWLINE, FST_text_constants.PAGE_NEWLINE
Yellow()
.text "No border. No expansion RAM."
.byte FST_text_constants.PAGE_END
PAGE_TEXT_END:
