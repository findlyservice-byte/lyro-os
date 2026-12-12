#!/usr/bin/env python3
"""Generate LYRO's native Android bootanimation.zip using only Python stdlib."""

from __future__ import annotations

import argparse
import math
import struct
import zipfile
import zlib
from pathlib import Path

WIDTH = 240
HEIGHT = 533
FPS = 24
FRAME_COUNT = 24

# LYRO's wordmark as clean vector-like line segments.
WORDMARK = [
    # L
    ((-112, -27), (-112, 27)),
    ((-112, 27), (-78, 27)),
    # Y
    ((-62, -27), (-43, 0)),
    ((-24, -27), (-43, 0)),
    ((-43, 0), (-43, 27)),
    # R
    ((-9, 27), (-9, -27)),
    ((-9, -27), (17, -27)),
    ((17, -27), (29, -17)),
    ((29, -17), (29, -7)),
    ((29, -7), (17, 0)),
    ((17, 0), (-9, 0)),
    ((8, 0), (29, 27)),
    # O
    ((50, -19), (61, -27)),
    ((61, -27), (85, -27)),
    ((85, -27), (97, -19)),
    ((97, -19), (97, 19)),
    ((97, 19), (85, 27)),
    ((85, 27), (61, 27)),
    ((61, 27), (50, 19)),
    ((50, 19), (50, -19)),
]


def png_chunk(kind: bytes, data: bytes) -> bytes:
    return (
        struct.pack(">I", len(data))
        + kind
        + data
        + struct.pack(">I", zlib.crc32(kind + data) & 0xFFFFFFFF)
    )


def encode_png(rows: list[bytes], width: int, height: int) -> bytes:
    raw = b"".join(b"\x00" + row for row in rows)
    header = struct.pack(">2I5B", width, height, 8, 6, 0, 0, 0)
    return (
        b"\x89PNG\r\n\x1a\n"
        + png_chunk(b"IHDR", header)
        + png_chunk(b"IDAT", zlib.compress(raw, 6))
        + png_chunk(b"IEND", b"")
    )


def segment_distance(x: float, y: float, segment: tuple[tuple[int, int], tuple[int, int]]) -> float:
    (x1, y1), (x2, y2) = segment
    vx = x2 - x1
    vy = y2 - y1
    length_sq = vx * vx + vy * vy
    if length_sq == 0:
        return math.hypot(x - x1, y - y1)
    t = max(0.0, min(1.0, ((x - x1) * vx + (y - y1) * vy) / length_sq))
    return math.hypot(x - (x1 + t * vx), y - (y1 + t * vy))


def render_frame(frame: int, width: int, height: int, frame_count: int) -> bytes:
    phase = (2.0 * math.pi * frame) / frame_count
    pulse = 1.0 + 0.035 * math.sin(phase)
    center_x = width / 2.0
    center_y = height / 2.0
    ring_rx = 108.0 * pulse
    ring_ry = 87.0 * pulse
    pixels: list[bytes] = []

    for y in range(height):
        row = bytearray(width * 4)
        for x in range(width):
            dx = (x - center_x) / ring_rx
            dy = (y - center_y) / ring_ry
            radius = math.sqrt(dx * dx + dy * dy)

            ring = math.exp(-((radius - 1.0) ** 2) / 0.0045)
            core = math.exp(-(radius * radius) * 2.8)
            vertical = y / max(1, height - 1)

            r = 7.0 + 5.0 * vertical + 33.0 * core + 39.0 * ring
            g = 8.0 + 7.0 * vertical + 28.0 * core + 27.0 * ring
            b = 20.0 + 20.0 * vertical + 67.0 * core + 91.0 * ring
            offset = x * 4
            row[offset] = min(255, int(r))
            row[offset + 1] = min(255, int(g))
            row[offset + 2] = min(255, int(b))
            row[offset + 3] = 255
        pixels.append(bytes(row))

    # Draw the LYRO wordmark in white with soft cyan/violet underglow.
    logo_x = center_x
    logo_y = center_y
    for y in range(int(logo_y - 42), int(logo_y + 43)):
        row_index = y
        mutable = bytearray(pixels[row_index])
        for x in range(28, width - 28):
            px = x - logo_x
            py = y - logo_y
            distance = min(segment_distance(px, py, segment) for segment in WORDMARK)
            if distance <= 4.4:
                offset = x * 4
                mutable[offset] = 246
                mutable[offset + 1] = 244
                mutable[offset + 2] = 255
            elif distance <= 7.5:
                offset = x * 4
                glow = (7.5 - distance) / 3.1
                mutable[offset] = min(255, mutable[offset] + int(32 * glow))
                mutable[offset + 2] = min(255, mutable[offset + 2] + int(70 * glow))
        pixels[row_index] = bytes(mutable)

    # A thin cyan-violet signature line below the wordmark.
    line_y = int(center_y + 54)
    line = bytearray(pixels[line_y])
    for x in range(centre_left := int(center_x - 74), int(center_x + 74)):
        progress = (x - centre_left) / 148.0
        fade = max(0.0, min(1.0, min(progress * 9.0, (1.0 - progress) * 9.0)))
        offset = x * 4
        line[offset] = int(95 * fade)
        line[offset + 1] = int((135 + 65 * progress) * fade)
        line[offset + 2] = int(245 * fade)
    pixels[line_y] = bytes(line)

    return encode_png(pixels, width, height)


def create_bootanimation(output: Path, width: int, height: int, fps: int, frame_count: int) -> None:
    if width < 160 or height < 240 or fps < 1 or frame_count < 2:
        raise ValueError("Boot animation dimensions, frame rate or frame count are invalid")
    output.parent.mkdir(parents=True, exist_ok=True)
    description = f"{width} {height} {fps}\\np 0 0 part0\\n"

    with zipfile.ZipFile(output, "w", compression=zipfile.ZIP_STORED) as archive:
        archive.writestr("desc.txt", description)
        for frame in range(frame_count):
            name = f"part0/{frame:05d}.png"
            info = zipfile.ZipInfo(name, date_time=(2020, 1, 1, 0, 0, 0))
            info.compress_type = zipfile.ZIP_STORED
            archive.writestr(info, render_frame(frame, width, height, frame_count))

    with zipfile.ZipFile(output, "r") as archive:
        names = archive.namelist()
        if "desc.txt" not in names or len([n for n in names if n.endswith(".png")]) != frame_count:
            raise RuntimeError("Generated boot animation failed its archive validation")

    print(f"LYRO boot animation generated: {output} ({frame_count} frames, {width}x{height}, {fps} fps)")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", required=True, type=Path, help="Destination bootanimation.zip")
    parser.add_argument("--width", type=int, default=WIDTH, help="Frame width in pixels")
    parser.add_argument("--height", type=int, default=HEIGHT, help="Frame height in pixels")
    parser.add_argument("--fps", type=int, default=FPS, help="Frames per second")
    parser.add_argument("--frames", type=int, default=FRAME_COUNT, help="Number of animation frames")
    args = parser.parse_args()
    create_bootanimation(args.output, args.width, args.height, args.fps, args.frames)


if __name__ == "__main__":
    main()
