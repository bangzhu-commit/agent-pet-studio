# Troubleshooting

## Environment

| Symptom | Likely cause | Resolution |
|---|---|---|
| `doctor` cannot find Codex | app is not in `/Applications` or the installed version uses another path | confirm the macOS desktop app installation |
| `hatch-pet` is missing | the installed app version does not expose the bundled workflow | update and restart Codex |
| Pillow is missing | CLI dependencies are not installed | run `python -m pip install -e .` in a virtual environment |
| `~/.codex/pets` is missing | no local pet has been installed yet | hatch the first pet; `doctor` is intentionally read-only |

## Package errors

- **Wrong dimensions:** The toolkit validates the macOS local v2 format: 1536×2288, 8×11, 192×208 cells. A web upload image or intermediate 8×9 atlas is not the final package.
- **Empty used frame:** Regenerate or reassemble that state. A transparent placeholder is not valid motion.
- **Nontransparent unused frame:** Clear only the cells after the final used column in a standard row.
- **Hidden RGB residue:** Fully transparent pixels retain color. Clear hidden RGB and perform edge despill before packaging.

## Visual failures

- **Identity drift:** Reattach the canonical base and identity anchors to every row-generation job.
- **Cropped wings, tail feathers, shell, or long body:** Regenerate the complete row with a common safe margin and scale.
- **Duplicate head or fragments:** Inspect the entire row and GIF; regenerate the full row rather than patching one frame.
- **`running` looks like locomotion:** Replace it with focused, continuous work behavior.
- **Correct label but unreadable direction:** Labels are not evidence. Use unlabeled A/B axis review and fail ambiguous cardinals.
- **Scale pop between directions:** Inspect area, center, baseline, and the normal-size loop; regenerate the containing direction row.
- **Green or magenta fringe:** Run one deterministic edge-despill pass, validate, and avoid repeated regeneration after cleanup has passed.

Generate a JSON report:

```bash
python -m agent_pet_studio validate <pet-directory> --json report.json
```

Regenerate review media without changing the pet:

```bash
python -m agent_pet_studio preview <pet-directory> --out ./qa-v2
```

A structurally valid package can still be visually wrong. Human review remains authoritative for identity and anatomy.
