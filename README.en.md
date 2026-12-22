# agent-pet-studio

> Turn a beloved pet—or any animal you love—into a Codex desktop companion.

![Layue Didi running, jumping, waving, and waiting](assets/agent-pet-studio-hero.webp)

[简体中文](README.md) · [5-minute quick start](docs/en/quickstart.md) · [Full Layue Didi retrospective](docs/en/layue-didi-retrospective.md)

`agent-pet-studio` helps you turn a beloved pet—or simply any animal you love—into a desktop companion that keeps you company while you work, waits for your next message, and occasionally causes a little mischief in the macOS Codex app.

It is not a second pet generator and does not copy OpenAI's built-in generation pipeline. Non-technical users use the identity brief in this repository to work with Codex's built-in `hatch-pet` and `$imagegen`. Advanced users can validate the package, transparency, and human-review media with the included Python CLI.

## New: a playful break interruption every 40 minutes

![Layue Didi 40-minute break reminder concept demo](assets/demo/layue-didi-break-reminder.gif)

The repository now includes [`AgentPetBreak`](apps/AgentPetBreak), a working macOS menu bar app. Every 40 minutes by default, Layue Didi runs in from the bottom of the current display, jumps, raises a paw, and asks whether you want a five-minute break. With no interaction, the scene leaves automatically within 17.5 seconds.

- It does not modify Codex or pause any Codex task.
- The running animation is click-through; only the reminder card accepts clicks.
- It requests no Accessibility, Screen Recording, or Input Monitoring permission.
- The interval can be set to 20, 40, or 60 minutes, with snooze, pause, and “quiet for today” actions.

[View the runnable source and instructions](apps/AgentPetBreak/README.en.md) · [Download the higher-quality MP4 demo](assets/demo/layue-didi-break-reminder.mp4)

## Shortest path

1. Start a task in the macOS Codex desktop app.
2. Upload 3–8 natural photos of your pet. Each photo only needs to contribute one useful kind of information.
3. Send Codex this request:

   ```text
   Use the built-in hatch-pet workflow and $imagegen to create and install a v2 Codex desktop pet from these photos. Build a pet identity brief first. Do not assume the pet is a cat, dog, or four-legged animal, and map every motion to the body structure that is actually visible.
   ```

4. For a more structured request, generate a complete identity brief:

   ```bash
   python -m venv .venv
   source .venv/bin/activate
   python -m pip install -e .
   python -m agent_pet_studio brief --lang en --out my-pet-brief.md
   ```

5. Validate and preview the completed package:

   ```bash
   python -m agent_pet_studio doctor
   python -m agent_pet_studio validate ~/.codex/pets/<pet-id>
   python -m agent_pet_studio preview ~/.codex/pets/<pet-id> --out ./qa
   ```

The species field is optional. The brief focuses on silhouette, texture, natural movement, identity anchors, and structures that must not be invented.

## Look before naming the species

Choose 3–8 photos that collectively show useful information roles:

- full silhouette and body proportions;
- head, eyes, beak, ears, crest, antennae, or head scales;
- profile structure, body length, shell curve, or tail;
- fur, feathers, scales, shell, spots, stripes, or color regions;
- signature tail, wings, fins, shell, horns, or claws;
- natural standing, sitting, resting, flying, swimming, crawling, coiling, or shell-peeking posture;
- a recognizable alert, sleepy, curious, shy, playful, or affectionate moment.

Never restrain, flip, spread wings, or force movement just to take a reference photo. Existing natural photos are usually better. See the [photo selection guide](docs/en/photo-guide.md).

## Fixed states, authentic movement

Codex requires nine standard animation states and 16 look directions, but the pet does not need to become cat-like or humanoid.

| Codex state | Species-neutral expression |
|---|---|
| `idle` | breathing, blinking, fin sway, feather movement, antenna motion, a head peeking from a shell |
| `running-left/right` | walking, running, hopping, crawling, slithering, swimming, flying |
| `waving` | wing movement, nodding, tail movement, a raised paw, antenna movement, peeking |
| `jumping` | leaping, fluttering, rising, stretching, briefly leaving the ground |
| `failed` | lowering the head, retracting, folding wings, sinking, curling up |
| `running` | focused observation, continuous fin movement, quick antenna activity, or another “task in progress” behavior |

See the full [anatomy and motion mapping guide](docs/en/motion-mapping.md).

## What the tools do—and do not do

| Command | Purpose |
|---|---|
| `doctor` | Read-only checks for macOS, Codex, `hatch-pet`, Python, Pillow, and the local pets directory |
| `validate` | Validate `pet.json`, v2 dimensions, the 8×11 grid, used/unused cells, and transparency |
| `preview` | Render a contact sheet, nine GIFs, and a 16-direction review sheet |
| `brief` | Interactively create a species-neutral identity brief and reusable prompt |

The automated checks only establish that the package is structurally valid. Identity, anatomical plausibility, and motion semantics still require human review.

## The Layue Didi case

[`examples/layue-didi`](examples/layue-didi) is a complete real-world example based on a silver classic tabby cat. It includes:

- `pet.json` and a transparent `spritesheet.webp`;
- nine state GIFs;
- an 8×11 contact sheet and 16-direction review sheet;
- a sanitized QA summary.

The repository does not contain the seven original photos, session logs, email data, local paths, or account information. Layue Didi is one cat example—not a universal template.

## Documentation

- [5-minute quick start](docs/en/quickstart.md)
- [Photo selection guide](docs/en/photo-guide.md)
- [Anatomy and motion mapping](docs/en/motion-mapping.md)
- [Full Layue Didi retrospective](docs/en/layue-didi-retrospective.md)
- [Troubleshooting](docs/en/troubleshooting.md)
- [Privacy and sharing](docs/en/privacy-sharing.md)
- [Codex v2 technical specification](docs/en/v2-spec.md)
- [Parrot, turtle, fish, and long-bodied reptile briefs](examples/briefs/en)

## License and disclaimer

- Starting with the commit introducing [MIT + NO CLAUDE License (MITNC-1.0)](LICENSE), the project's original code, scripts and documentation are source-available under that license. Earlier [Apache-2.0 versions](https://github.com/bangzhu-commit/agent-pet-studio/blob/fc1b8f5e9dc22ebff274cd3c599a0c9bf9764a69/LICENSE) retain their original terms.
- Independent developers may use Claude or Claude Code for their own projects under Section 2(c). Section 2(a) excludes Anthropic, its affiliates and others acting on their behalf. Tool use grants Anthropic no rights to retain, train on, evaluate on or otherwise use the licensed work. Check the service’s data handling terms before uploading it.
- Third-party components retain their own licenses.
- Generated Layue Didi art: [CC BY-NC 4.0](ASSET_LICENSE.md), non-commercial use only.
- The project hero, demo GIF/MP4, and the sprite bundled with `AgentPetBreak` all use generated Layue Didi art and are therefore also licensed under CC BY-NC 4.0.
- This is an unofficial community project. It is not affiliated with, endorsed by, or sponsored by OpenAI. Codex, ChatGPT, and related marks belong to their respective owners.
- This repository does not redistribute OpenAI's built-in `hatch-pet` implementation. Follow the workflow and format bundled with your installed Codex version.
