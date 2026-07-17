#!/usr/bin/env python3
from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter


ROOT = Path(__file__).resolve().parents[1]
SPRITESHEET = ROOT / "examples" / "layue-didi" / "spritesheet.webp"
OUTPUT = ROOT / "assets" / "agent-pet-studio-hero.webp"

WIDTH = 1600
HEIGHT = 640
CELL_WIDTH = 192
CELL_HEIGHT = 208


def crop(sheet: Image.Image, row: int, column: int) -> Image.Image:
    return sheet.crop(
        (
            column * CELL_WIDTH,
            row * CELL_HEIGHT,
            (column + 1) * CELL_WIDTH,
            (row + 1) * CELL_HEIGHT,
        )
    )


def rounded_shadow(
    image: Image.Image,
    box: tuple[int, int, int, int],
    radius: int,
    blur: int = 28,
) -> None:
    shadow = Image.new("RGBA", image.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(shadow)
    shifted = (box[0], box[1] + 12, box[2], box[3] + 12)
    draw.rounded_rectangle(shifted, radius=radius, fill=(18, 25, 35, 95))
    image.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(blur)))


def place_cat(
    image: Image.Image,
    sprite: Image.Image,
    *,
    center_x: int,
    ground_y: int,
    scale: float,
) -> None:
    sprite = sprite.resize(
        (int(sprite.width * scale), int(sprite.height * scale)),
        Image.Resampling.LANCZOS,
    )
    alpha = sprite.getchannel("A")
    shadow = Image.new("RGBA", sprite.size, (25, 31, 37, 0))
    shadow.putalpha(
        alpha.filter(ImageFilter.GaussianBlur(13)).point(lambda value: int(value * 0.27))
    )
    x = center_x - sprite.width // 2
    y = ground_y - sprite.height
    image.alpha_composite(shadow, (x + 8, y + 18))
    image.alpha_composite(sprite, (x, y))


def build() -> None:
    sheet = Image.open(SPRITESHEET).convert("RGBA")

    canvas = Image.new("RGBA", (WIDTH, HEIGHT), (236, 233, 224, 255))
    draw = ImageDraw.Draw(canvas)

    # Warm, quiet background that lets the silver tabby remain the focal point.
    for y in range(HEIGHT):
        progress = y / max(1, HEIGHT - 1)
        color = (
            int(242 - 24 * progress),
            int(239 - 30 * progress),
            int(230 - 27 * progress),
            255,
        )
        draw.line((0, y, WIDTH, y), fill=color)

    draw.ellipse((-140, -210, 520, 450), fill=(207, 222, 207, 115))
    draw.ellipse((1180, -160, 1750, 410), fill=(230, 202, 167, 105))
    draw.ellipse((475, 410, 1120, 780), fill=(191, 214, 209, 105))

    card = (72, 60, WIDTH - 72, HEIGHT - 58)
    rounded_shadow(canvas, card, 46)
    draw.rounded_rectangle(
        card,
        radius=46,
        fill=(251, 250, 246, 220),
        outline=(255, 255, 255, 225),
        width=2,
    )

    # A soft ground line ties the different motions into one small story.
    draw.rounded_rectangle(
        (132, 485, WIDTH - 132, 506),
        radius=10,
        fill=(136, 154, 146, 40),
    )
    draw.ellipse((760, 76, 784, 100), fill=(84, 114, 97, 70))
    draw.ellipse((795, 86, 813, 104), fill=(84, 114, 97, 55))
    draw.ellipse((827, 73, 849, 95), fill=(84, 114, 97, 65))

    actions = [
        (crop(sheet, 2, 4), 270, 495, 1.42),
        (crop(sheet, 4, 3), 625, 455, 1.52),
        (crop(sheet, 3, 1), 990, 500, 1.48),
        (crop(sheet, 6, 2), 1345, 500, 1.47),
    ]
    for sprite, center_x, ground_y, scale in actions:
        place_cat(
            canvas,
            sprite,
            center_x=center_x,
            ground_y=ground_y,
            scale=scale,
        )

    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    canvas.convert("RGB").save(OUTPUT, "WEBP", quality=92, method=6)
    print(OUTPUT)


if __name__ == "__main__":
    build()
