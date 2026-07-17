# 5-minute quick start

You do not need to know sprite-sheet technology or the pet's exact species or breed. Version 0.1 targets the macOS Codex desktop app.

## 1. Choose 3–8 natural photos

Do not mechanically collect “front, left, and right” views. Ask what each existing photo contributes:

- Does it show the full silhouette and proportions?
- Can you see the head, eyes, beak, antennae, or scales?
- Does it explain the tail, wings, fins, shell, or a long body?
- Does it capture a recognizable posture or personality?

Skip redundant photos. A slightly imperfect photo can still be valuable when it is the clearest evidence of a signature marking.

## 2. Build the identity brief in Codex

Upload the photos and send:

```text
Use the built-in hatch-pet workflow and $imagegen to create and install a v2 Codex desktop pet from these photos.

Build an identity brief first:
1. Explain whether each photo contributes silhouette, head, profile, surface texture, signature anatomy, posture, or personality.
2. Derive identity anchors that stay consistent across photos.
3. List people, furniture, enclosures, aquarium decoration, medical equipment, and other animals as exclusions.
4. Do not guess an uncertain species or breed.
5. Every action must respect the observable anatomy. Do not add limbs or humanoid gestures.

Before generation, show me the identity brief and your adaptation for all nine standard states.
```

Or generate a structured request with this repository:

```bash
python -m venv .venv
source .venv/bin/activate
python -m pip install -e .
python -m agent_pet_studio brief --lang en --out my-pet-brief.md
```

## 3. Review the motion mapping

The state name expresses a product meaning, not a required animal action:

- `running-left/right` is desktop travel: walking, hopping, crawling, slithering, swimming, or flying are all valid.
- `running` means “task in progress,” not literal running.
- `waving` means greeting; it does not require a hand.
- `failed` may be retracting, folding wings, sinking, or curling up.
- `review` may be expressed through gaze, head direction, body direction, or a pause.

If an action needs an impossible joint rotation, change the action design instead of redesigning the animal.

## 4. Let Codex generate and install the pet

A full v2 run usually includes:

1. identity and style confirmation;
2. a canonical base design;
3. nine standard animation rows;
4. 16 clockwise look directions;
5. deterministic 8×11 atlas assembly;
6. crop, transparency, motion, and direction QA;
7. local installation.

The run can be paused. When intermediate artifacts are saved, resume from the last validated stage rather than regenerating everything.

## 5. Validate the result

```bash
python -m agent_pet_studio doctor
python -m agent_pet_studio validate ~/.codex/pets/<pet-id>
python -m agent_pet_studio preview ~/.codex/pets/<pet-id> --out ./qa
```

After `validate` passes, inspect the contact sheet, direction sheet, and nine GIFs:

- the same pet identity persists across every state;
- no extra legs, wings, antennae, heads, or floating fragments appear;
- long bodies, tail feathers, wings, fins, and shells are not cropped;
- left and right travel face the correct direction;
- `running` reads as focused work rather than duplicated travel;
- the 16 look directions form a continuous clockwise loop without flips or scale pops.

## 6. Sanitize before sharing

The minimum public package is:

```text
<pet-id>/
├── pet.json
└── spritesheet.webp
```

You may add regenerated previews and a sanitized QA summary. Do not publish original photos, session logs, run directories, medical records, or EXIF metadata.
