# macOS Codex local pet v2 specification

> This page describes the macOS local v2 package verified by this project in July 2026. The bundled Codex contract may change. Follow the `hatch-pet` workflow in your installed app. Web upload formats may differ.

## Package

```text
<pet-id>/
├── pet.json
└── spritesheet.webp
```

Minimal manifest:

```json
{
  "id": "my-pet",
  "displayName": "My Pet",
  "description": "A short public description with no private information.",
  "spriteVersionNumber": 2,
  "spritesheetPath": "spritesheet.webp"
}
```

`spritesheetPath` must be a relative path inside the package.

## Atlas

- alpha-capable WebP or PNG;
- 1536×2288;
- 8 columns × 11 rows;
- 192×208 cells;
- `spriteVersionNumber: 2`.

| Row | State | Used columns | Duration |
|---:|---|---:|---|
| 0 | `idle` | 0–5; column 6 is the neutral exception | 280, 110, 110, 140, 140, 320 ms |
| 1 | `running-right` | 0–7 | 120 ms each; final 220 ms |
| 2 | `running-left` | 0–7 | 120 ms each; final 220 ms |
| 3 | `waving` | 0–3 | 140 ms each; final 280 ms |
| 4 | `jumping` | 0–4 | 140 ms each; final 280 ms |
| 5 | `failed` | 0–7 | 140 ms each; final 240 ms |
| 6 | `waiting` | 0–5 | 150 ms each; final 260 ms |
| 7 | `running` | 0–5 | 120 ms each; final 220 ms |
| 8 | `review` | 0–5 | 150 ms each; final 280 ms |
| 9 | look A | 0–7 | `000` through `157.5` |
| 10 | look B | 0–7 | `180` through `337.5` |

Unused cells after the final standard-state frame must be fully transparent, except that v2 row 0 column 6 contains the required neutral look frame. Row 0 column 7 remains transparent. All 16 direction cells are used.

Clockwise direction order:

```text
000, 022.5, 045, 067.5, 090, 112.5, 135, 157.5,
180, 202.5, 225, 247.5, 270, 292.5, 315, 337.5
```

`000` means up, not neutral. The neutral frame lives at row 0 column 6, while the ordinary idle loop uses columns 0–5.

## Validation boundary

The CLI checks the manifest, safe relative path, version, image format and dimensions, required/unused cells, alpha, and hidden RGB residue. It cannot decide whether the identity, anatomy, state meaning, or direction is visually correct. A passing format report is the beginning of human QA, not the end.
