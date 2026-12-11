#!/usr/bin/env python3
"""Generate LYRO's default Android wallpaper using only the Python standard library."""

from __future__ import annotations

import argparse
import math
import struct
import zlib
from pathlib import Path

WIDTH = 1080
HEIGHT = 2400


def png_chunk(kind: bytes, data: bytes) -> bytes:
    return (
        struct.pack(">I", len(data))
        + kind
        + data
        + struct.pack(">I", zlib.crc32(kind + data) & 0xFFFFFFFF)
    )


def encode_png(rows: list[bytes]) -> bytes:
    raw = b"".join(b"\x00" + row for row in rows)
    header = struct.pack(">2I5B", WIDTH, HEIGHT, 8, 2, 0, 0, 0)
    return (
        b"\x89PNG\r\n\x1a\n"
        + png_chunk(b"IHDR", header)
        + png_chunk(b"IDAT", zlib.compress(raw, 7))
        + png_chunk(b"IEND", b"")
    )


def render_wallpaper() -> bytes:
    rows: list[bytes] = []
    for y in range(HEIGHT):
        t = y / (HEIGHT - 1)
        row = bytearray(WIDTH * 3)

        path_a = 0.48 + 0.19 * math.sin(t * 5.2 - 0.85) + 0.055 * (t - 0.5)
        path_b = 0.52 - 0.24 * math.sin(t * 4.7 + 0.25)
        ribbon_mix = max(0.0, min(1.0, t * 1.15))
        ribbon_r = 119.0 * (1.0 - ribbon_mix) + 58.0 * ribbon_mix
        ribbon_g = 86.0 * (1.0 - ribbon_mix) + 184.0 * ribbon_mix
        ribbon_b = 247.0 * (1.0 - ribbon_mix) + 246.0 * ribbon_mix

        for x in range(WIDTH):
            xn = x / (WIDTH - 1)
            da = xn - path_a
            db = xn - path_b

            halo_a = math.exp(-(da * da) / 0.012)
            core_a = math.exp(-(da * da) / 0.00072)
            halo_b = math.exp(-(db * db) / 0.026)
            core_b = math.exp(-(db * db) / 0.0015)

            center_glow = math.exp(
                -(((xn - 0.52) ** 2) / 0.10 + ((t - 0.42) ** 2) / 0.075)
            )
            lower_glow = math.exp(
                -(((xn - 0.50) ** 2) / 0.24 + ((t - 0.90) ** 2) / 0.045)
            )

            base_r = 7.0 + 5.0 * t + 10.0 * center_glow
            base_g = 8.0 + 7.0 * t + 8.0 * center_glow
            base_b = 19.0 + 14.0 * t + 20.0 * center_glow + 12.0 * lower_glow

            r = base_r + 31.0 * halo_a + ribbon_r * 0.80 * core_a + 12.0 * halo_b + 25.0 * core_b
            g = base_g + 24.0 * halo_a + ribbon_g * 0.76 * core_a + 34.0 * halo_b + 72.0 * core_b
            b = base_b + 62.0 * halo_a + ribbon_b * 0.84 * core_a + 78.0 * halo_b + 104.0 * core_b

            offset = x * 3
            row[offset] = min(255, int(r))
            row[offset + 1] = min(255, int(g))
            row[offset + 2] = min(255, int(b))

        rows.append(bytes(row))
    return encode_png(rows)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", required=True, type=Path, help="Destination default_wallpaper.png")
    args = parser.parse_args()

    args.output.parent.mkdir(parents=True, exist_ok=True)
    data = render_wallpaper()
    args.output.write_bytes(data)

    with args.output.open("rb") as image:
        header = image.read(24)
    if not header.startswith(b"\x89PNG\r\n\x1a\n"):
        raise RuntimeError("Generated wallpaper is not a PNG image")
    width, height = struct.unpack(">II", header[16:24])
    if (width, height) != (WIDTH, HEIGHT):
        raise RuntimeError("Generated wallpaper has unexpected dimensions")

    print(f"LYRO default wallpaper generated: {args.output} ({WIDTH}x{HEIGHT})")


if __name__ == "__main__":
    main()
