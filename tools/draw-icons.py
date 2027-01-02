#!/usr/bin/env python3
"""Draws the addon's own icons, as flat as the map pin beside them: a golden gavel for recipes that can be
sold on the auction house, and a gray one with a red slash for those that cannot.

Usage: draw-icons.py [preview.png]
Writes Formularium/Icons/*.tga. With a file name, it also writes a picture of both, large and as in game.
Nothing is copied from the game: the shapes are only numbers below, in a square of 32 by 32, from the top
left. Only the colors match the game's: the gold of its headings, and the bronze of the map pin.
"""
import math
import struct
import sys
import zlib
from pathlib import Path

ICONS = Path(__file__).resolve().parent.parent / "Formularium" / "Icons"
SIZE = 32  # a power of two, as the game needs
SAMPLES = 6  # per pixel and direction, for smooth edges
OUTLINE, EDGE = (20, 11, 5), 1.5
GOLD, BRONZE = (255, 210, 0), (176, 112, 32)
GRAY, DARK = (158, 158, 158), (104, 104, 104)
RED = (225, 30, 20)


def bar(x1, y1, x2, y2, width, color):
    return x1, y1, x2, y2, width / 2, color


def gavel(main, second):
    return [  # the last one is in front
        bar(13, 13, 28.6, 28.6, 4.4, second),       # the handle
        bar(2, 28.8, 15, 28.8, 3.4, second),        # the block
        bar(7.5, 18.5, 18.5, 7.5, 9.5, main),       # the head, across the handle
        bar(4.6, 21.4, 7.4, 18.6, 13, main),        # its two ends
        bar(18.6, 7.4, 21.4, 4.6, 13, main),
    ]


SHAPES = {
    "Sellable": [gavel(GOLD, BRONZE)],
    "NotSellable": [gavel(GRAY, DARK), [bar(3.5, 28.5, 28.5, 3.5, 4, RED)]],
}


def inside(x, y, shape, extra):
    x1, y1, x2, y2, half, _ = shape
    length = math.hypot(x2 - x1, y2 - y1)
    along = ((x - x1) * (x2 - x1) + (y - y1) * (y2 - y1)) / length
    across = ((x - x1) * (y2 - y1) - (y - y1) * (x2 - x1)) / length
    return -extra <= along <= length + extra and abs(across) <= half + extra


def color_at(x, y, groups):
    """The color of the frontmost shape here, or None. Every shape has a dark outline."""
    for shape in (shape for group in reversed(groups) for shape in reversed(group)):
        if inside(x, y, shape, 0):
            return shape[5]
        if inside(x, y, shape, EDGE):
            return OUTLINE
    return None


def draw(size, groups):
    """Rows of pixels from the top, each as red, green, blue and opacity"""
    steps = [(n + 0.5) / SAMPLES for n in range(SAMPLES)]
    rows = []
    for row in range(size):
        line = []
        for column in range(size):
            colors = [color_at((column + i) * 32 / size, (row + j) * 32 / size, groups) for j in steps for i in steps]
            hits = [color for color in colors if color]
            # Empty pixels get the color of the outline, so that no bright edge appears when it is scaled
            mixed = [round(sum(part) / len(hits)) for part in zip(*hits)] if hits else OUTLINE
            line.append((*mixed, round(255 * len(hits) / len(colors))))
        rows.append(line)
    return rows


def write_tga(path, rows):
    header = struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, SIZE, SIZE, 32, 8)
    body = b"".join(bytes((b, g, r, a)) for row in reversed(rows) for r, g, b, a in row)  # from the bottom
    path.parent.mkdir(exist_ok=True)
    path.write_bytes(header + body)


def write_preview(path):
    """Each icon large, and beside it at twice and once the size in the game, on the brown of its window"""
    ground = (36, 27, 21)
    canvas = [[ground] * 660 for _ in range(272)]
    for n, groups in enumerate(SHAPES.values()):
        for size, left, top in ((256, 8, 8), (44, 272, 80), (22, 283, 150)):
            for y, row in enumerate(draw(size, groups)):
                for x, (*color, alpha) in enumerate(row):
                    canvas[top + y][330 * n + left + x] = tuple(
                        round((c * alpha + g * (255 - alpha)) / 255) for c, g in zip(color, ground))
    raw = b"".join(b"\0" + bytes(part for pixel in row for part in pixel) for row in canvas)

    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))

    Path(path).write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", 660, 272, 8, 2, 0, 0, 0))
                           + chunk(b"IDAT", zlib.compress(raw)) + chunk(b"IEND", b""))


def main():
    for name, groups in SHAPES.items():
        write_tga(ICONS / f"{name}.tga", draw(SIZE, groups))
        print(f"Formularium/Icons/{name}.tga written")
    if len(sys.argv) > 1:
        write_preview(sys.argv[1])


if __name__ == "__main__":
    main()
