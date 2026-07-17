from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

from .constants import (
    ANIMATION_ROWS,
    ATLAS_COLUMNS,
    CELL_HEIGHT,
    CELL_WIDTH,
    LOOK_DIRECTIONS,
)
from .validate import validate_pet


def _checkerboard(width: int, height: int, tile: int = 12) -> Image.Image:
    image = Image.new("RGB", (width, height), "#f6f4ef")
    draw = ImageDraw.Draw(image)
    alt = "#e4e0d8"
    for top in range(0, height, tile):
        for left in range(0, width, tile):
            if (left // tile + top // tile) % 2:
                draw.rectangle((left, top, left + tile - 1, top + tile - 1), fill=alt)
    return image


def _composite_frame(frame: Image.Image, scale: float = 1.0) -> Image.Image:
    width = round(CELL_WIDTH * scale)
    height = round(CELL_HEIGHT * scale)
    sprite = frame.resize((width, height), Image.Resampling.LANCZOS)
    background = _checkerboard(width, height, max(4, round(12 * scale)))
    background.paste(sprite, (0, 0), sprite)
    return background


def _load_pet(pet_directory: Path) -> Image.Image:
    report = validate_pet(pet_directory)
    if not report["ok"]:
        message = "\n".join(report["errors"])
        raise ValueError(f"Pet package is not valid:\n{message}")
    spritesheet = pet_directory / report["atlas"]["path"]
    with Image.open(spritesheet) as opened:
        return opened.convert("RGBA")


def _frame(image: Image.Image, row: int, column: int) -> Image.Image:
    left = column * CELL_WIDTH
    top = row * CELL_HEIGHT
    return image.crop((left, top, left + CELL_WIDTH, top + CELL_HEIGHT))


def make_contact_sheet(image: Image.Image) -> Image.Image:
    scale = 0.5
    preview_width = round(CELL_WIDTH * scale)
    preview_height = round(CELL_HEIGHT * scale)
    label_width = 154
    header_height = 34
    canvas = Image.new(
        "RGB",
        (label_width + preview_width * ATLAS_COLUMNS, header_height + preview_height * 11),
        "#171717",
    )
    draw = ImageDraw.Draw(canvas)
    font = ImageFont.load_default()
    draw.text((12, 11), "Codex pet v2 · 8 × 11", fill="#f7f3ea", font=font)

    row_names = [spec.state for spec in ANIMATION_ROWS] + [
        "look 000–157.5",
        "look 180–337.5",
    ]
    for row, name in enumerate(row_names):
        top = header_height + row * preview_height
        draw.text((12, top + preview_height // 2 - 5), name, fill="#f7f3ea", font=font)
        for column in range(ATLAS_COLUMNS):
            cell = _composite_frame(_frame(image, row, column), scale)
            canvas.paste(cell, (label_width + column * preview_width, top))
    return canvas


def make_direction_sheet(image: Image.Image) -> Image.Image:
    columns = 4
    label_height = 24
    panel_width = CELL_WIDTH
    panel_height = CELL_HEIGHT + label_height
    canvas = Image.new(
        "RGB", (columns * panel_width, 4 * panel_height), "#171717"
    )
    draw = ImageDraw.Draw(canvas)
    font = ImageFont.load_default()
    for index, direction in enumerate(LOOK_DIRECTIONS):
        row = 9 + index // 8
        column = index % 8
        panel_x = (index % columns) * panel_width
        panel_y = (index // columns) * panel_height
        draw.text(
            (panel_x + 8, panel_y + 7),
            f"{direction} degrees",
            fill="#f7f3ea",
            font=font,
        )
        cell = _composite_frame(_frame(image, row, column))
        canvas.paste(cell, (panel_x, panel_y + label_height))
    return canvas


def render_previews(pet_directory: str | Path, output_directory: str | Path) -> list[Path]:
    pet_dir = Path(pet_directory).expanduser()
    out_dir = Path(output_directory).expanduser()
    out_dir.mkdir(parents=True, exist_ok=True)
    preview_dir = out_dir / "previews"
    preview_dir.mkdir(parents=True, exist_ok=True)

    image = _load_pet(pet_dir)
    outputs: list[Path] = []

    contact_path = out_dir / "contact-sheet.png"
    make_contact_sheet(image).save(contact_path)
    outputs.append(contact_path)

    direction_path = out_dir / "look-directions.png"
    make_direction_sheet(image).save(direction_path)
    outputs.append(direction_path)

    for spec in ANIMATION_ROWS:
        frames = [
            _composite_frame(_frame(image, spec.row, column))
            for column in range(spec.frame_count)
        ]
        path = preview_dir / f"{spec.state}.gif"
        frames[0].save(
            path,
            save_all=True,
            append_images=frames[1:],
            duration=list(spec.durations_ms),
            loop=0,
            optimize=False,
        )
        outputs.append(path)

    return outputs
