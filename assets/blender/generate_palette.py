"""Generates the 256x256 4x4 color palette texture (palette.png) for SCRAP TITAN.
Pure Python (stdlib only) so it runs in Blender's embedded Python or standalone Python 3.
"""

import os
import struct
import zlib

# 4x4 grid (top-to-bottom rows, left-to-right columns)
PALETTE_HEX = [
    # Row 1: Diorama Warm Industrial
    "D49B4B", "C45A32", "7D8590", "383D47",
    # Row 2: Structural & Earth
    "585D66", "1F2229", "A68B6B", "5F6B52",
    # Row 3: Accents & Details
    "B87344", "E6B830", "D8DDE4", "4A505A",
    # Row 4: 4 Neon Accents (Cores, Alarm, Abyssal, Overcharge)
    "00F0FF", "FF2438", "D028FF", "64FF50",
]


def _hex_to_rgb(hex_str: str) -> tuple[int, int, int]:
    return int(hex_str[0:2], 16), int(hex_str[2:4], 16), int(hex_str[4:6], 16)


def _png_chunk(chunk_type: bytes, data: bytes) -> bytes:
    chunk = chunk_type + data
    return struct.pack(">I", len(data)) + chunk + struct.pack(">I", zlib.crc32(chunk) & 0xFFFFFFFF)


def generate_palette(output_path: str, size: int = 256) -> str:
    cell = size // 4
    colors = [_hex_to_rgb(h) for h in PALETTE_HEX]

    raw_rows = bytearray()
    for y in range(size):
        raw_rows.append(0)  # PNG filter type 0 (None)
        grid_y = min(3, y // cell)
        for x in range(size):
            grid_x = min(3, x // cell)
            r, g, b = colors[grid_y * 4 + grid_x]
            raw_rows.extend((r, g, b))

    ihdr = struct.pack(">IIBBBBB", size, size, 8, 2, 0, 0, 0)
    idat = zlib.compress(bytes(raw_rows), level=9)

    png_bytes = (
        b"\x89PNG\r\n\x1a\n"
        + _png_chunk(b"IHDR", ihdr)
        + _png_chunk(b"IDAT", idat)
        + _png_chunk(b"IEND", b"")
    )

    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    with open(output_path, "wb") as f:
        f.write(png_bytes)

    return output_path


if __name__ == "__main__":
    here = os.path.dirname(os.path.abspath(__file__))
    out = generate_palette(os.path.join(here, "palette.png"))
    print(f"[ScrapTitan] Generated palette texture: {out}")
