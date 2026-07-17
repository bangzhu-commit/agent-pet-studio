from __future__ import annotations

import json
from pathlib import Path
from typing import Any

from PIL import Image, UnidentifiedImageError

from .constants import (
    ANIMATION_ROWS,
    ATLAS_COLUMNS,
    ATLAS_HEIGHT,
    ATLAS_ROWS,
    ATLAS_WIDTH,
    CELL_HEIGHT,
    CELL_WIDTH,
    EXTENDED_NEUTRAL_LOOK_FRAME,
    SPRITE_VERSION,
)


def _cell_box(row: int, column: int) -> tuple[int, int, int, int]:
    left = column * CELL_WIDTH
    top = row * CELL_HEIGHT
    return (left, top, left + CELL_WIDTH, top + CELL_HEIGHT)


def _alpha_count(image: Image.Image) -> int:
    alpha = image.getchannel("A")
    histogram = alpha.histogram()
    return sum(histogram[1:])


def _transparent_rgb_residue(image: Image.Image) -> int:
    data = image.convert("RGBA").tobytes()
    count = 0
    for index in range(0, len(data), 4):
        red, green, blue, alpha = data[index : index + 4]
        if alpha == 0 and (red or green or blue):
            count += 1
    return count


def _safe_spritesheet_path(pet_dir: Path, raw_path: Any) -> tuple[Path | None, str | None]:
    if not isinstance(raw_path, str) or not raw_path.strip():
        return None, "`spritesheetPath` must be a non-empty relative path."

    candidate = Path(raw_path)
    if candidate.is_absolute() or ".." in candidate.parts:
        return None, "`spritesheetPath` must stay inside the pet directory."

    root = pet_dir.resolve()
    resolved = (root / candidate).resolve()
    if not resolved.is_relative_to(root):
        return None, "`spritesheetPath` resolves outside the pet directory."
    return resolved, None


def validate_pet(pet_directory: str | Path) -> dict[str, Any]:
    pet_dir = Path(pet_directory).expanduser()
    report: dict[str, Any] = {
        "ok": False,
        "pet_directory": str(pet_dir),
        "manifest": {},
        "atlas": {},
        "errors": [],
        "warnings": [],
        "cells": [],
    }
    errors: list[str] = report["errors"]
    warnings: list[str] = report["warnings"]

    if not pet_dir.is_dir():
        errors.append(f"Pet directory does not exist: {pet_dir}")
        return report

    manifest_path = pet_dir / "pet.json"
    if not manifest_path.is_file():
        errors.append("Missing pet.json.")
        return report

    try:
        manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        errors.append(f"Cannot read pet.json: {exc}")
        return report

    if not isinstance(manifest, dict):
        errors.append("pet.json must contain a JSON object.")
        return report

    report["manifest"] = {
        "id": manifest.get("id"),
        "displayName": manifest.get("displayName"),
        "description": manifest.get("description"),
        "spriteVersionNumber": manifest.get("spriteVersionNumber"),
        "spritesheetPath": manifest.get("spritesheetPath"),
    }

    for field in ("id", "displayName", "description"):
        if not isinstance(manifest.get(field), str) or not manifest[field].strip():
            errors.append(f"`{field}` must be a non-empty string.")

    if manifest.get("spriteVersionNumber") != SPRITE_VERSION:
        errors.append(f"`spriteVersionNumber` must be {SPRITE_VERSION}.")

    spritesheet_path, path_error = _safe_spritesheet_path(
        pet_dir, manifest.get("spritesheetPath")
    )
    if path_error:
        errors.append(path_error)
        return report
    assert spritesheet_path is not None

    if not spritesheet_path.is_file():
        errors.append(f"Missing spritesheet: {manifest.get('spritesheetPath')}")
        return report

    try:
        with Image.open(spritesheet_path) as opened:
            source_format = opened.format
            source_mode = opened.mode
            source_has_alpha = "A" in opened.getbands() or "transparency" in opened.info
            image = opened.convert("RGBA")
    except (OSError, UnidentifiedImageError) as exc:
        errors.append(f"Cannot open spritesheet: {exc}")
        return report

    width, height = image.size
    atlas_info = {
        "path": manifest.get("spritesheetPath"),
        "format": source_format,
        "mode": "RGBA",
        "width": width,
        "height": height,
        "columns": ATLAS_COLUMNS,
        "rows": ATLAS_ROWS,
        "cell_width": CELL_WIDTH,
        "cell_height": CELL_HEIGHT,
    }
    report["atlas"] = atlas_info

    if source_format not in {"PNG", "WEBP"}:
        errors.append("Spritesheet format must be PNG or WebP.")
    if (width, height) != (ATLAS_WIDTH, ATLAS_HEIGHT):
        errors.append(
            f"Spritesheet must be {ATLAS_WIDTH}×{ATLAS_HEIGHT}; got {width}×{height}."
        )
        return report

    if not source_has_alpha:
        errors.append(f"Source image mode {source_mode} does not have an alpha channel.")

    residue = _transparent_rgb_residue(image)
    atlas_info["transparent_rgb_residue_pixels"] = residue
    if residue:
        warnings.append(
            f"{residue} fully transparent pixels retain hidden RGB values; "
            "clear them before final packaging."
        )

    row_specs = {spec.row: spec for spec in ANIMATION_ROWS}
    for row in range(ATLAS_ROWS):
        for column in range(ATLAS_COLUMNS):
            if row <= 8:
                spec = row_specs[row]
                state = spec.state
                used = column < spec.frame_count or (
                    row,
                    column,
                ) == EXTENDED_NEUTRAL_LOOK_FRAME
            else:
                state = "look-directions"
                used = True

            frame = image.crop(_cell_box(row, column))
            nontransparent = _alpha_count(frame)
            report["cells"].append(
                {
                    "row": row,
                    "column": column,
                    "state": state,
                    "used": used,
                    "nontransparent_pixels": nontransparent,
                }
            )
            if used and nontransparent == 0:
                errors.append(f"Used cell row {row}, column {column} is empty.")
            if not used and nontransparent != 0:
                errors.append(
                    f"Unused cell row {row}, column {column} must be fully transparent."
                )

    report["ok"] = not errors
    return report
