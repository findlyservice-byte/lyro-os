#!/usr/bin/env python3
"""Validate a generated Android bootanimation.zip for a specific LYRO target."""

from __future__ import annotations

import argparse
import struct
import zipfile
from pathlib import Path


PNG_SIGNATURE = b"\x89PNG\r\n\x1a\n"


def validate(path: Path, width: int, height: int, fps: int, frames: int) -> None:
    if not path.is_file():
        raise SystemExit(f"ERROR: archive does not exist: {path}")

    try:
        with zipfile.ZipFile(path, "r") as archive:
            corrupt = archive.testzip()
            if corrupt is not None:
                raise SystemExit(f"ERROR: corrupt ZIP member: {corrupt}")

            names = archive.namelist()
            if names.count("desc.txt") != 1:
                raise SystemExit("ERROR: archive must contain exactly one desc.txt")

            description = archive.read("desc.txt").decode("ascii").splitlines()
            expected_header = f"{width} {height} {fps}"
            if not description or description[0] != expected_header:
                raise SystemExit(
                    f"ERROR: expected desc.txt header {expected_header!r}, "
                    f"got {description[0] if description else '<empty>'!r}"
                )
            if len(description) < 2 or description[1] != "p 0 0 part0":
                raise SystemExit("ERROR: desc.txt must contain the part0 playback entry")

            frame_names = sorted(name for name in names if name.endswith(".png"))
            expected_names = [f"part0/{index:05d}.png" for index in range(frames)]
            if frame_names != expected_names:
                raise SystemExit(
                    f"ERROR: expected {frames} sequential part0 PNG frames; "
                    f"found {len(frame_names)}"
                )

            for name in frame_names:
                info = archive.getinfo(name)
                if info.compress_type != zipfile.ZIP_STORED:
                    raise SystemExit(f"ERROR: Android boot frame must be uncompressed: {name}")

                data = archive.read(name)
                if len(data) < 24 or not data.startswith(PNG_SIGNATURE):
                    raise SystemExit(f"ERROR: invalid PNG frame: {name}")

                actual_width, actual_height = struct.unpack(">II", data[16:24])
                if (actual_width, actual_height) != (width, height):
                    raise SystemExit(
                        f"ERROR: {name} is {actual_width}x{actual_height}; "
                        f"expected {width}x{height}"
                    )
    except (OSError, zipfile.BadZipFile, UnicodeDecodeError) as error:
        raise SystemExit(f"ERROR: cannot validate {path}: {error}") from error

    print(
        f"PASS: {path} — {width}x{height}, {fps} fps, "
        f"{frames} valid uncompressed PNG frames."
    )


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path)
    parser.add_argument("--width", type=int, required=True)
    parser.add_argument("--height", type=int, required=True)
    parser.add_argument("--fps", type=int, required=True)
    parser.add_argument("--frames", type=int, default=24)
    args = parser.parse_args()

    if min(args.width, args.height, args.fps, args.frames) < 1:
        parser.error("width, height, fps and frames must be positive")
    validate(args.archive, args.width, args.height, args.fps, args.frames)


if __name__ == "__main__":
    main()
