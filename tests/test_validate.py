from __future__ import annotations

import json
import tempfile
import unittest
from pathlib import Path

from PIL import Image, ImageDraw

from agent_pet_studio.constants import (
    ANIMATION_ROWS,
    ATLAS_HEIGHT,
    ATLAS_WIDTH,
    CELL_HEIGHT,
    CELL_WIDTH,
    EXTENDED_NEUTRAL_LOOK_FRAME,
)
from agent_pet_studio.validate import validate_pet


def make_valid_pet(root: Path) -> Path:
    pet_dir = root / "sample"
    pet_dir.mkdir()
    manifest = {
        "id": "sample",
        "displayName": "Sample",
        "description": "A test pet.",
        "spriteVersionNumber": 2,
        "spritesheetPath": "spritesheet.webp",
    }
    (pet_dir / "pet.json").write_text(
        json.dumps(manifest), encoding="utf-8"
    )
    image = Image.new("RGBA", (ATLAS_WIDTH, ATLAS_HEIGHT), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    for spec in ANIMATION_ROWS:
        for column in range(spec.frame_count):
            left = column * CELL_WIDTH + 20
            top = spec.row * CELL_HEIGHT + 20
            draw.rectangle(
                (left, top, left + 40, top + 40),
                fill=(80, 120, 180, 255),
            )
    neutral_row, neutral_column = EXTENDED_NEUTRAL_LOOK_FRAME
    left = neutral_column * CELL_WIDTH + 20
    top = neutral_row * CELL_HEIGHT + 20
    draw.rectangle(
        (left, top, left + 40, top + 40),
        fill=(80, 120, 180, 255),
    )
    for row in (9, 10):
        for column in range(8):
            left = column * CELL_WIDTH + 20
            top = row * CELL_HEIGHT + 20
            draw.rectangle(
                (left, top, left + 40, top + 40),
                fill=(80, 120, 180, 255),
            )
    image.save(pet_dir / "spritesheet.webp", lossless=True)
    return pet_dir


class ValidatePetTests(unittest.TestCase):
    def test_valid_package_passes(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            pet_dir = make_valid_pet(Path(temporary))
            report = validate_pet(pet_dir)
            self.assertTrue(report["ok"], report["errors"])
            self.assertEqual(report["atlas"]["width"], ATLAS_WIDTH)
            self.assertEqual(len(report["cells"]), 88)

    def test_unused_cell_must_be_transparent(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            pet_dir = make_valid_pet(Path(temporary))
            path = pet_dir / "spritesheet.webp"
            with Image.open(path) as opened:
                image = opened.convert("RGBA")
            draw = ImageDraw.Draw(image)
            draw.rectangle(
                (
                    7 * CELL_WIDTH + 20,
                    20,
                    7 * CELL_WIDTH + 50,
                    50,
                ),
                fill=(255, 0, 0, 255),
            )
            image.save(path, lossless=True)
            report = validate_pet(pet_dir)
            self.assertFalse(report["ok"])
            self.assertTrue(
                any("Unused cell row 0, column 7" in item for item in report["errors"])
            )

    def test_path_traversal_is_rejected(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            pet_dir = make_valid_pet(Path(temporary))
            manifest_path = pet_dir / "pet.json"
            manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
            manifest["spritesheetPath"] = "../outside.webp"
            manifest_path.write_text(json.dumps(manifest), encoding="utf-8")
            report = validate_pet(pet_dir)
            self.assertFalse(report["ok"])
            self.assertTrue(
                any("inside the pet directory" in item for item in report["errors"])
            )
