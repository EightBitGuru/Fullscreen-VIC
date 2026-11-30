// Full Screen Text video constants, which Full Screen Bitmap shares
// Copyright (C) 2026 8BitGuru <the8bitguru@gmail.com>

.filenamespace FST_runtime_constants

// Video standards
.label PAL_FRAME        = 22152     // PAL cycles per frame (312 lines of 71 cycles)
.label NTSC_FRAME       = 16965     // NTSC cycles per frame (261 lines of 65 cycles)
.label PAL_LINE         = 71        // PAL cycles per raster line
.label NTSC_LINE        = 65        // NTSC cycles per raster line

.label SCREEN_BASE      = $08       // $900F: black screen and border, normal characters

// The fullscreen windows, as wide as xvic's window shows and as tall as its full-border picture. The widths were measured in the window itself: xvic's
// screenshots are of whole raster lines, which reach further to the right than the window does. With a horizontal origin of 0, as on NTSC, xvic draws
// the window a raster line lower than its first line says, which leaves a black line above and below it
.label PAL_COLUMNS      = 32        // Characters across, the most that xvic shows on PAL
.label PAL_XORIGIN      = 2         // $9000: horizontal origin, in units of 4 pixels
.label PAL_TOPLINE      = 18        // First raster line of the window (even), the first line of the picture with xvic's full borders
.label NTSC_COLUMNS     = 29        // Characters across, the most that xvic shows on NTSC
.label NTSC_XORIGIN     = 0         // $9000: horizontal origin, in units of 4 pixels
.label NTSC_TOPLINE     = 4         // First raster line of the window (even), the first line of the picture with xvic's full borders
