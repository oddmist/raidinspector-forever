#!/usr/bin/env python3
"""Build Media/Overpass-SemiBold.ttf from the upstream Overpass font.

    python3 tools/make_font.py path/to/upstream/Overpass-SemiBold.ttf

Source: https://github.com/RedHatOfficial/Overpass (SIL Open Font License 1.1,
see Media/OFL.txt). The glyphs are unchanged. Upstream capitals sit above the
middle of the line, so this moves the line's top and bottom to centre them, and
drops the digital signature that the change would invalidate.
"""
import struct
import sys
from pathlib import Path

ASCENT, DESCENT = 1970, 570  # out of 2000 units per em; capitals are 1400 tall


def checksum(data):
    data += b"\0" * (-len(data) % 4)
    return sum(struct.unpack(">%dI" % (len(data) // 4), data)) & 0xFFFFFFFF


def main():
    font = Path(sys.argv[1]).read_bytes()
    tables = {}
    for i in range(struct.unpack(">H", font[4:6])[0]):
        tag, _, offset, length = struct.unpack(">4sIII", font[12 + 16 * i:28 + 16 * i])
        tables[tag] = bytearray(font[offset:offset + length])
    tables.pop(b"DSIG", None)

    struct.pack_into(">hhh", tables[b"hhea"], 4, ASCENT, -DESCENT, 0)
    struct.pack_into(">hhhHH", tables[b"OS/2"], 68, ASCENT, -DESCENT, 0, ASCENT, DESCENT)
    struct.pack_into(">I", tables[b"head"], 8, 0)

    count = len(tables)
    power = count.bit_length() - 1
    header = font[:4] + struct.pack(">HHHH", count, 16 << power, power, 16 * (count - 2 ** power))
    offset, body = 12 + 16 * count, b""
    for tag, data in sorted(tables.items()):
        data = bytes(data)
        header += struct.pack(">4sIII", tag, checksum(data), offset + len(body), len(data))
        body += data + b"\0" * (-len(data) % 4)

    result = bytearray(header + body)
    head = next(struct.unpack(">I", result[i + 8:i + 12])[0]
                for i in range(12, 12 + 16 * count, 16) if result[i:i + 4] == b"head")
    struct.pack_into(">I", result, head + 8, (0xB1B0AFBA - checksum(bytes(result))) & 0xFFFFFFFF)

    target = Path(__file__).resolve().parent.parent / "Media" / "Overpass-SemiBold.ttf"
    target.write_bytes(result)
    print(target, len(result), "bytes")


main()
