#!/usr/bin/env python3
"""Validate canonical 96x96 character atlas dimensions and frame placement."""

from __future__ import annotations

import sys
import xml.etree.ElementTree as ET
from pathlib import Path

CELL = 96
ATLASES = {
    "assets/characters/player_outcast.svg": (6, 1),
    "assets/characters/player_gothic_atlas.svg": (6, 6),
    "assets/characters/npc_gothic_atlas.svg": (6, 4),
    "assets/characters/special_atlas.svg": (6, 21),
}


def fail(message: str) -> None:
    print(f"CHARACTER ASSET ERROR: {message}", file=sys.stderr)
    raise SystemExit(1)


def parse_dimension(value: str | None, label: str, path: str) -> int:
    if value is None:
        fail(f"{path}: missing {label}")
    try:
        return int(float(value.removesuffix("px")))
    except ValueError:
        fail(f"{path}: invalid {label}={value!r}")


def main() -> None:
    for filename, (columns, rows) in ATLASES.items():
        path = Path(filename)
        if not path.is_file():
            fail(f"missing atlas {filename}")

        try:
            root = ET.parse(path).getroot()
        except ET.ParseError as error:
            fail(f"{filename}: invalid SVG/XML ({error})")

        width = parse_dimension(root.get("width"), "width", filename)
        height = parse_dimension(root.get("height"), "height", filename)
        if (width, height) != (columns * CELL, rows * CELL):
            fail(
                f"{filename}: expected {columns * CELL}x{rows * CELL}, "
                f"got {width}x{height}"
            )

        frames = [
            child for child in list(root)
            if child.tag.rsplit("}", 1)[-1] == "g"
        ]
        expected = columns * rows
        if len(frames) != expected:
            fail(f"{filename}: expected {expected} top-level frames, got {len(frames)}")

        seen: set[tuple[int, int]] = set()
        for index, frame in enumerate(frames):
            transform = frame.get("transform", "")
            if not transform and filename.endswith("player_outcast.svg") and index == 0:
                x, y = 0, 0
            else:
                if not transform.startswith("translate(") or not transform.endswith(")"):
                    fail(f"{filename}: frame {index} has no canonical translate(x y)")
                try:
                    x_text, y_text = transform[len("translate("):-1].replace(",", " ").split()
                    x, y = round(float(x_text)), round(float(y_text))
                except (ValueError, TypeError):
                    fail(f"{filename}: frame {index} has invalid transform {transform!r}")

            if x % CELL or y % CELL:
                fail(f"{filename}: frame {index} is off the {CELL}px grid at ({x},{y})")
            if not (0 <= x < width and 0 <= y < height):
                fail(f"{filename}: frame {index} lies outside atlas at ({x},{y})")
            coordinate = (x, y)
            if coordinate in seen:
                fail(f"{filename}: duplicate frame origin {coordinate}")
            seen.add(coordinate)

        expected_positions = {
            (column * CELL, row * CELL)
            for row in range(rows)
            for column in range(columns)
        }
        if seen != expected_positions:
            fail(f"{filename}: frame origins do not fill the canonical {columns}x{rows} grid")

        print(f"OK {filename}: {columns}x{rows} frames, {CELL}x{CELL} each")

    # Protagonist gameplay atlas must retain its distinct black hair, crimson lining and Victorian coat palette.
    player_svg = Path("assets/characters/player_gothic_atlas.svg").read_text(encoding="utf-8")
    if player_svg.count('<g transform="translate(') != 36:
        fail("player_gothic_atlas.svg: expected 36 canonical animation frames")
    for token in ('#11121b', '#42232f', '#c99b83', '#c1a16d'):
        if token not in player_svg:
            fail(f"player_gothic_atlas.svg: missing protagonist identity detail {token}")

    # The player atlas previously had a second pair of shoulder polygons layered over the arm sleeves.
    # Keep one readable arm silhouette per side to prevent a four-arm appearance during action frames.
    player_atlas_text = Path("assets/characters/player_gothic_atlas.svg").read_text(encoding="utf-8")
    forbidden_arm_overlays = (
        'points="31,43 39,40 44,47 39,55 34,52"',
        'points="56,40 64,43 62,54 57,55 53,47"',
    )
    for overlay in forbidden_arm_overlays:
        if overlay in player_atlas_text:
            fail("player_gothic_atlas.svg: duplicate shoulder/arm overlay creates extra arms")

    # Identity rows must contain six separate frame groups and non-identical frame markup.
    special_path = Path("assets/characters/special_atlas.svg")
    special_root = ET.parse(special_path).getroot()
    groups = [child for child in list(special_root) if child.tag.rsplit("}", 1)[-1] == "g"]
    for row in range(21):
        row_groups = groups[row * 6:(row + 1) * 6]
        if len(row_groups) != 6:
            fail(f"special_atlas.svg: row {row} does not contain six frames")
        if len({ET.tostring(group, encoding="unicode") for group in row_groups}) < 2:
            fail(f"special_atlas.svg: row {row} has no frame-to-frame pose variation")

    print("All canonical character atlases passed structural validation.")


if __name__ == "__main__":
    main()
