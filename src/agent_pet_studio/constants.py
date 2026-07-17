from __future__ import annotations

from dataclasses import dataclass

SPRITE_VERSION = 2
ATLAS_COLUMNS = 8
ATLAS_ROWS = 11
CELL_WIDTH = 192
CELL_HEIGHT = 208
ATLAS_WIDTH = ATLAS_COLUMNS * CELL_WIDTH
ATLAS_HEIGHT = ATLAS_ROWS * CELL_HEIGHT
EXTENDED_NEUTRAL_LOOK_FRAME = (0, 6)


@dataclass(frozen=True)
class AnimationRow:
    row: int
    state: str
    frame_count: int
    durations_ms: tuple[int, ...]


ANIMATION_ROWS = (
    AnimationRow(0, "idle", 6, (280, 110, 110, 140, 140, 320)),
    AnimationRow(1, "running-right", 8, (120, 120, 120, 120, 120, 120, 120, 220)),
    AnimationRow(2, "running-left", 8, (120, 120, 120, 120, 120, 120, 120, 220)),
    AnimationRow(3, "waving", 4, (140, 140, 140, 280)),
    AnimationRow(4, "jumping", 5, (140, 140, 140, 140, 280)),
    AnimationRow(5, "failed", 8, (140, 140, 140, 140, 140, 140, 140, 240)),
    AnimationRow(6, "waiting", 6, (150, 150, 150, 150, 150, 260)),
    AnimationRow(7, "running", 6, (120, 120, 120, 120, 120, 220)),
    AnimationRow(8, "review", 6, (150, 150, 150, 150, 150, 280)),
)

LOOK_DIRECTIONS = (
    "000",
    "022.5",
    "045",
    "067.5",
    "090",
    "112.5",
    "135",
    "157.5",
    "180",
    "202.5",
    "225",
    "247.5",
    "270",
    "292.5",
    "315",
    "337.5",
)
