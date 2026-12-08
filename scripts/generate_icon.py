#!/usr/bin/env python3
"""
Generate an opaque 1024x1024 24-bit RGB AppIcon.png for LayarTV.
Uses the exact Broadcast Monitor tokens from DESIGN.md without external dependencies.
"""

import os
import struct
import zlib

WIDTH = 1024
HEIGHT = 1024

BG_CARBON = (0x11, 0x13, 0x15)
BEZEL_SLATE = (0x26, 0x2C, 0x34)
MONITOR_FILL = (0x17, 0x1A, 0x1F)
VERMILION = (0xC9, 0x3B, 0x1E)
CHALK = (0xF4, 0xF3, 0xEF)


def fill_rect(buf, x0, y0, x1, y1, color):
    r, g, b = color
    x0 = max(0, x0)
    y0 = max(0, y0)
    x1 = min(WIDTH, x1)
    y1 = min(HEIGHT, y1)
    row_bytes = bytes((r, g, b)) * (x1 - x0)
    for y in range(y0, y1):
        start = (y * WIDTH + x0) * 3
        buf[start:start + len(row_bytes)] = row_bytes


def fill_rounded_rect(buf, x0, y0, x1, y1, radius, color):
    r, g, b = color
    x0_i, y0_i = max(0, x0), max(0, y0)
    x1_i, y1_i = min(WIDTH, x1), min(HEIGHT, y1)
    rad = max(0, radius)
    r2 = rad * rad

    fill_rect(buf, x0_i + rad, y0_i, x1_i - rad, y1_i, color)
    fill_rect(buf, x0_i, y0_i + rad, x0_i + rad, y1_i - rad, color)
    fill_rect(buf, x1_i - rad, y0_i + rad, x1_i, y1_i - rad, color)

    corners = [
        (x0_i + rad, y0_i + rad, -1, -1),
        (x1_i - rad - 1, y0_i + rad, 1, -1),
        (x0_i + rad, y1_i - rad - 1, -1, 1),
        (x1_i - rad - 1, y1_i - rad - 1, 1, 1),
    ]
    for cx, cy, sx, sy in corners:
        for dy in range(0, rad + 1):
            y = cy + sy * dy
            if y < 0 or y >= HEIGHT:
                continue
            for dx in range(0, rad + 1):
                if dx * dx + dy * dy <= r2:
                    x = cx + sx * dx
                    if 0 <= x < WIDTH:
                        idx = (y * WIDTH + x) * 3
                        buf[idx] = r
                        buf[idx + 1] = g
                        buf[idx + 2] = b


def write_png_rgb(path, width, height, rgb_bytes):
    def chunk(tag, data):
        return (
            struct.pack("!I", len(data))
            + tag
            + data
            + struct.pack("!I", zlib.crc32(tag + data) & 0xFFFFFFFF)
        )

    raw = bytearray()
    stride = width * 3
    for y in range(height):
        raw.append(0)  # Filter type None
        row_start = y * stride
        raw.extend(rgb_bytes[row_start:row_start + stride])

    ihdr = struct.pack("!IIBBBBB", width, height, 8, 2, 0, 0, 0)
    idat = zlib.compress(bytes(raw), level=9)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", idat) + chunk(b"IEND", b"")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(png)


def main():
    buf = bytearray(bytes(BG_CARBON) * (WIDTH * HEIGHT))

    # Outer 16:9 broadcast monitor frame centered in the 1024x1024 canvas
    # Monitor outer box: 112..912 x 252..772 (800x520)
    fill_rounded_rect(buf, 112, 252, 912, 772, 48, BEZEL_SLATE)
    fill_rounded_rect(buf, 124, 264, 900, 760, 40, MONITOR_FILL)

    # Left Broadcast Vermilion tally bar inside the monitor housing
    fill_rounded_rect(buf, 176, 336, 206, 688, 12, VERMILION)

    # Geometric sans monogram "LT" centered beside the tally bar
    # Letter L: x 292..498, y 356..668, stroke 68
    fill_rounded_rect(buf, 292, 356, 360, 668, 10, CHALK)
    fill_rounded_rect(buf, 292, 600, 504, 668, 10, CHALK)

    # Letter T: x 544..816, y 356..668, stroke 68
    fill_rounded_rect(buf, 544, 356, 816, 424, 10, CHALK)
    fill_rounded_rect(buf, 646, 356, 714, 668, 10, CHALK)

    # Small vermilion on-air tally square at top-right inside monitor bezel
    fill_rounded_rect(buf, 804, 302, 844, 342, 8, VERMILION)

    out_path = os.path.join(
        os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
        "App",
        "Assets.xcassets",
        "AppIcon.appiconset",
        "AppIcon.png",
    )
    write_png_rgb(out_path, WIDTH, HEIGHT, buf)
    print(f"Generated 24-bit RGB icon at {out_path} ({os.path.getsize(out_path)} bytes)")


if __name__ == "__main__":
    main()
