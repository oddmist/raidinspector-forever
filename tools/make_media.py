#!/usr/bin/env python3
"""Draws the addon's icons into Media/ as white 32-bit TGA files.

The addon tints them at runtime. Run from anywhere: python3 tools/make_media.py
"""
import math
import os
import struct

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "Media")


# Signed distances: negative inside the shape, positive outside.
def line(ax, ay, bx, by, width):
    def d(x, y):
        dx, dy = bx - ax, by - ay
        length = dx * dx + dy * dy
        t = 0 if length == 0 else max(0, min(1, ((x - ax) * dx + (y - ay) * dy) / length))
        return math.hypot(x - ax - t * dx, y - ay - t * dy) - width / 2
    return d


def disc(cx, cy, r):
    return lambda x, y: math.hypot(x - cx, y - cy) - r


def ring(cx, cy, r, width):
    return lambda x, y: abs(math.hypot(x - cx, y - cy) - r) - width / 2


def path(points, width):
    return [line(*a, *b, width) for a, b in zip(points, points[1:])]


def write(name, w, h, shapes):
    data = bytearray()
    for y in range(h):
        for x in range(w):
            dist = min(s(x + 0.5, y + 0.5) for s in shapes)
            alpha = max(0, min(1, 0.5 - dist))
            data += bytes((255, 255, 255, round(alpha * 255)))
    # Type 2 = uncompressed true colour, 0x28 = 8 alpha bits + top-left origin
    header = struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, w, h, 32, 0x28)
    with open(os.path.join(OUT, name + ".tga"), "wb") as f:
        f.write(header + data)


os.makedirs(OUT, exist_ok=True)

write("circle", 32, 32, [disc(16, 16, 15)])
write("pill", 64, 32, [line(16, 16, 48, 16, 30)])
write("close", 32, 32, [line(8, 8, 24, 24, 3), line(24, 8, 8, 24, 3)])
write("chevron", 32, 32, path([(8, 12), (16, 20), (24, 12)], 3.5))
write("plus", 32, 32, [line(16, 7, 16, 25, 3.5), line(7, 16, 25, 16, 3.5)])
write("minus", 32, 32, [line(7, 16, 25, 16, 3.5)])

# Magnifier with a check mark in the lens
write("logo", 64, 64, [ring(27, 27, 20, 5), line(43, 43, 56, 56, 8)]
      + path([(18, 28), (25, 35), (37, 21)], 5))

# Sidebar icons
write("mode_presence", 32, 32, [ring(16, 16, 10, 3)])
write("mode_recommended", 32, 32, [ring(16, 16, 10, 3)] + path([(11, 16), (15, 20), (21, 13)], 3))
write("mode_sweat", 32, 32, [ring(16, 16, 10, 3), disc(16, 16, 5)])
write("editor", 32, 32, path([(6, 26), (8, 19), (21, 6), (26, 11), (13, 24), (6, 26)], 3))
write("transfer", 32, 32, path([(5, 11), (26, 11)], 3) + path([(20, 5), (26, 11), (20, 17)], 3)
      + path([(27, 22), (6, 22)], 3) + path([(12, 16), (6, 22), (12, 28)], 3))
