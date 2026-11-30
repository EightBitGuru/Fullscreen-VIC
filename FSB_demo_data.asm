// Full Screen Bitmap demo layout, frame tiles, shapes and text
// Copyright (C) 2026 8BitGuru <the8bitguru@gmail.com>

.filenamespace FSB_demo_data

.encoding "screencode_mixed"

.label SPIN_STEPS       = 64        // Steps in a full turn of a shape (a power of two)
.label SHAPE_COUNT      = 3         // Cube, octahedron and pyramid
.label SHAPE_PICTURES   = 160       // Pictures of each shape before the next
.label TITLE_Y          = 20        // Pixel row of the title
.label TITLE_PIXELS     = 8 * 18    // Width of the title in pixels

// The frame goes all around the screen, but for the two cells at the ends of the scroller's row, which the scroller runs through
.label PAL_FRAME_CELLS  = 2 * FST_runtime_constants.PAL_COLUMNS + 2 * (FSB_runtime_constants.PAL_ROWS - 2) - 2
.label NTSC_FRAME_CELLS = 2 * FST_runtime_constants.NTSC_COLUMNS + 2 * (FSB_runtime_constants.NTSC_ROWS - 2) - 2

LAYOUTS:				// PAL then NTSC
.pc = * "LAYOUTS"		// FSB_runtime_constants.LAYOUT_SIZE bytes each (28 bytes)
.byte FSB_runtime_constants.PAL_WINDOW_COL, FSB_runtime_constants.PAL_WINDOW_ROW, FSB_runtime_constants.PAL_FLIP_RASTER
.byte FSB_runtime_constants.PAL_SCROLL_ROW, (FST_runtime_constants.PAL_COLUMNS * 8 - TITLE_PIXELS) / 2, PAL_FRAME_CELLS
.word PAL_TILES, PAL_FRAME_CELL.lo, PAL_FRAME_CELL.hi, PAL_FRAME_TILE
.byte FSB_runtime_constants.NTSC_WINDOW_COL, FSB_runtime_constants.NTSC_WINDOW_ROW, FSB_runtime_constants.NTSC_FLIP_RASTER
.byte FSB_runtime_constants.NTSC_SCROLL_ROW, (FST_runtime_constants.NTSC_COLUMNS * 8 - TITLE_PIXELS) / 2, NTSC_FRAME_CELLS
.word NTSC_TILES, NTSC_FRAME_CELL.lo, NTSC_FRAME_CELL.hi, NTSC_FRAME_TILE
.errorif * - LAYOUTS != 2 * FSB_runtime_constants.LAYOUT_SIZE, "LAYOUTS rows are not FSB_runtime_constants.LAYOUT_SIZE bytes"

TITLE:
.pc = * "TITLE"			// 18 screen codes and $FF
.text "FULL SCREEN BITMAP"
.byte $FF

SCROLL_TEXT:			// Screen codes, ending with $FF
.pc = * "SCROLL_TEXT"
.text "Full Screen Bitmap on the VIC-20, right out to the edges of the picture.    "
.text "The frame around the screen is only 8 patterns, which its cells share.    "
.text "The spinning shape is drawn out of sight, then swapped in while the beam is below it.    "
.text "All of this fits in 4K of video memory.          "
.byte $FF


// The frame's tiles: top, bottom, left, right, then the corners (top left, top right, bottom left, bottom right). Each has a solid line two pixels
// wide on the outer edge and a dotted line inside it
.const TILE_TOP = 0
.const TILE_BOTTOM = 1
.const TILE_LEFT = 2
.const TILE_RIGHT = 3
.const TILE_TOPLEFT = 4
.const TILE_TOPRIGHT = 5
.const TILE_BOTTOMLEFT = 6
.const TILE_BOTTOMRIGHT = 7

// A line of the top or bottom edge. lowest is the last line of the bottom cells that is on the picture
.function topLine(line)
{
	.return line < 2 ? $FF : (line == 3 ? $AA : 0)
}
.function bottomLine(line, lowest)
{
	.return (line == lowest || line == lowest - 1) ? $FF : (line == lowest - 3 ? $AA : 0)
}
.function leftLine(line)
{
	.return $C0 | (mod(line, 2) == 0 ? $10 : 0)
}
.function rightLine(line)
{
	.return $03 | (mod(line, 2) == 0 ? $08 : 0)
}
.function tileByte(tile, line, lowest)
{
	.var below = line > lowest
	.if (tile == TILE_TOP) .return topLine(line)
	.if (tile == TILE_BOTTOM) .return bottomLine(line, lowest)
	.if (tile == TILE_LEFT) .return leftLine(line)
	.if (tile == TILE_RIGHT) .return rightLine(line)
	.if (tile == TILE_TOPLEFT) .return topLine(line) | leftLine(line)
	.if (tile == TILE_TOPRIGHT) .return topLine(line) | rightLine(line)
	.if (tile == TILE_BOTTOMLEFT) .return below ? 0 : bottomLine(line, lowest) | leftLine(line)
	.return below ? 0 : bottomLine(line, lowest) | rightLine(line)
}

PAL_TILES:				// The PAL picture ends on line 292, line 4 of the bottom cells
.pc = * "PAL_TILES"		// 8 tiles of 16 bytes (128 bytes)
.fill 128, tileByte(floor(i / 16), mod(i, 16), 4)

NTSC_TILES:				// All of the NTSC bottom cells are on the picture
.pc = * "NTSC_TILES"	// 8 tiles of 16 bytes (128 bytes)
.fill 128, tileByte(floor(i / 16), mod(i, 16), 15)


// The frame's cells, going clockwise from the top left, as [column, row, tile], leaving out the ends of the row at gap
.function frameCells(columns, rows, gap)
{
	.var cells = List()
	.for (var c = 0; c < columns; c++)
		.eval cells.add(List().add(c, 0, c == 0 ? TILE_TOPLEFT : (c == columns - 1 ? TILE_TOPRIGHT : TILE_TOP)))
	.for (var r = 1; r < rows - 1; r++)
	{
		.if (r != gap)
			.eval cells.add(List().add(columns - 1, r, TILE_RIGHT))
	}
	.for (var c = columns - 1; c >= 0; c--)
		.eval cells.add(List().add(c, rows - 1, c == 0 ? TILE_BOTTOMLEFT : (c == columns - 1 ? TILE_BOTTOMRIGHT : TILE_BOTTOM)))
	.for (var r = rows - 2; r > 0; r--)
	{
		.if (r != gap)
			.eval cells.add(List().add(0, r, TILE_LEFT))
	}
	.return cells
}

.var PALCELLS = frameCells(FST_runtime_constants.PAL_COLUMNS, FSB_runtime_constants.PAL_ROWS, FSB_runtime_constants.PAL_SCROLL_ROW)
.var NTSCCELLS = frameCells(FST_runtime_constants.NTSC_COLUMNS, FSB_runtime_constants.NTSC_ROWS, FSB_runtime_constants.NTSC_SCROLL_ROW)
.errorif PALCELLS.size() != PAL_FRAME_CELLS || NTSCCELLS.size() != NTSC_FRAME_CELLS, "The frame's cell count is wrong"

.pc = * "PAL_FRAME_CELL"		// Screen address of each cell of the PAL frame, lo-bytes then hi-bytes
PAL_FRAME_CELL:
.lohifill PAL_FRAME_CELLS, FSB_runtime_constants.MATRIX + PALCELLS.get(i).get(1) * FST_runtime_constants.PAL_COLUMNS + PALCELLS.get(i).get(0)

PAL_FRAME_TILE:			// Tile of each cell of the PAL frame
.pc = * "PAL_FRAME_TILE"
.fill PAL_FRAME_CELLS, PALCELLS.get(i).get(2)

.pc = * "NTSC_FRAME_CELL"
NTSC_FRAME_CELL:
.lohifill NTSC_FRAME_CELLS, FSB_runtime_constants.MATRIX + NTSCCELLS.get(i).get(1) * FST_runtime_constants.NTSC_COLUMNS + NTSCCELLS.get(i).get(0)

NTSC_FRAME_TILE:
.pc = * "NTSC_FRAME_TILE"
.fill NTSC_FRAME_CELLS, NTSCCELLS.get(i).get(2)
.errorif PAL_FRAME_CELLS > 255, "The frame's cells are counted in a byte"

CHASE_HUES:				// The colours that run around the frame
.pc = * "CHASE_HUES"	// 8 bytes
.byte 2, 4, 6, 3, 5, 7, 1, 7

SHAPE_HUES:				// Colour of each shape
.pc = * "SHAPE_HUES"	// SHAPE_COUNT bytes
.byte 7, 3, 5


// The shapes: vertices in their own units, and edges as pairs of vertex numbers
.var CUBE = List()
.for (var v = 0; v < 8; v++)
	.eval CUBE.add(List().add((v & 1) == 0 ? -1 : 1, (v & 2) == 0 ? -1 : 1, (v & 4) == 0 ? -1 : 1))
.var CUBEEDGES = List().add(0,1, 2,3, 4,5, 6,7, 0,2, 1,3, 4,6, 5,7, 0,4, 1,5, 2,6, 3,7)
.var OCTA = List().add(List().add(1.65, 0, 0), List().add(-1.65, 0, 0), List().add(0, 1.65, 0), List().add(0, -1.65, 0), List().add(0, 0, 1.65), List().add(0, 0, -1.65))
.var OCTAEDGES = List().add(0,2, 0,3, 0,4, 0,5, 1,2, 1,3, 1,4, 1,5, 2,4, 2,5, 3,4, 3,5)
.var PYRAMID = List().add(List().add(-1.15, 0.8, -1.15), List().add(1.15, 0.8, -1.15), List().add(1.15, 0.8, 1.15), List().add(-1.15, 0.8, 1.15), List().add(0, -1.5, 0))
.var PYRAMIDEDGES = List().add(0,1, 1,2, 2,3, 3,0, 0,4, 1,4, 2,4, 3,4)
.var SHAPES = List().add(CUBE, OCTA, PYRAMID)
.var EDGES = List().add(CUBEEDGES, OCTAEDGES, PYRAMIDEDGES)

// A vertex seen in the window at a step of the spin: turned about the upright axis and then about the horizontal one, in perspective from 5 units
// away. VIC pixels are wider than they are tall, so the picture is narrower than it is tall in pixels
.const SCALE_DOWN = 40
.const SCALE_ACROSS = SCALE_DOWN * 0.72
.function screenPoint(vertex, step)
{
	.var a = 2 * PI * step / SPIN_STEPS
	.var x = vertex.get(0) * cos(a) + vertex.get(2) * sin(a)
	.var z = vertex.get(2) * cos(a) - vertex.get(0) * sin(a)
	.var y = vertex.get(1) * cos(a) - z * sin(a)
	.var depth = vertex.get(1) * sin(a) + z * cos(a)
	.var near = 5 / (5 + depth)
	.return List().add(floor(80 + x * near * SCALE_ACROSS + 0.5), floor(80 + y * near * SCALE_DOWN + 0.5))
}

// Each shape's edges, as offsets of vertices in a step's list (two bytes a vertex), ending with $FF
.pc = * "shape edges and vertices"
.var edgeAddresses = List()
.for (var s = 0; s < SHAPE_COUNT; s++)
{
	.eval edgeAddresses.add(*)
	.for (var e = 0; e < EDGES.get(s).size(); e++)
		.byte 2 * EDGES.get(s).get(e)
	.byte $FF
}

// The vertices of each shape at each step of the spin: pixel column and row in the window
.var stepAddresses = List()
.for (var s = 0; s < SHAPE_COUNT; s++)
{
	.for (var step = 0; step < SPIN_STEPS; step++)
	{
		.eval stepAddresses.add(*)
		.for (var v = 0; v < SHAPES.get(s).size(); v++)
		{
			.var p = screenPoint(SHAPES.get(s).get(v), step)
			.errorif p.get(0) < 0 || p.get(0) >= FSB_runtime_constants.WINDOW_COLS * 8 || p.get(1) < 0 || p.get(1) >= FSB_runtime_constants.WINDOW_ROWS * 16, "A shape leaves the window"
			.byte p.get(0), p.get(1)
		}
	}
}

.pc = * "EDGE_LISTS"	// Address of each shape's edges
EDGE_LISTS:
.lohifill SHAPE_COUNT, edgeAddresses.get(i)

.pc = * "STEPS"			// Address of the vertices of each shape (64 steps each) at each step
STEPS:
.lohifill SHAPE_COUNT * SPIN_STEPS, stepAddresses.get(i)
.errorif SHAPE_COUNT * SPIN_STEPS > 256, "STEPS is indexed by a byte"
