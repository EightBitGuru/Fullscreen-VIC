// Full Screen disk image
// Copyright (C) 2026 8BitGuru <the8bitguru@gmail.com>

// Puts Full Screen Text and Full Screen Bitmap on one disk. Build fst.asm and fsb.asm first, which make fst.prg and fsb.prg (build.bat does all three)

.disk [filename="FULLSCRN.d64", name="FULLSCRN", id="2026"]
{
    [name="FST", type="prg", prgFiles="fst.prg"],
    [name="FSB", type="prg", prgFiles="fsb.prg"]
}
