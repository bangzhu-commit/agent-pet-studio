# Full Layue Didi production retrospective

## Outcome

The final pet is a round-faced, large-eyed silver classic tabby with a thick ringed tail:

- macOS Codex local v2 package;
- 1536×2288 RGBA WebP;
- 8×11 grid with 192×208 cells;
- nine standard states and 16 look directions;
- format, motion, direction semantics, blind review, and continuity checks passed;
- display name “腊月弟弟” (Layue Didi), while the stable technical ID remains `yinbao`.

The sanitized package is in [`examples/layue-didi`](../../examples/layue-didi). The seven raw photos and session logs are not published.

## 1. Why a simple replacement became a production workflow

“Replace the Codex robot with my cat” combined five separate problems:

1. identity consistency across angles, lighting, and poses;
2. mapping fixed product states to authentic animal behavior;
3. converting generative art into exact sprite geometry and transparency;
4. visual QA that goes beyond dimensions;
5. privacy-safe packaging and publication.

The resulting method became: **identity evidence → structural constraints → motion mapping → deterministic assembly → independent QA**.

## 2. Environment and tools

The run used macOS Codex Desktop, the bundled `hatch-pet` workflow, `$imagegen`, Python/Pillow, shell tools, and `jq`. Multiple isolated agents handled independent row generation, direction blind tests, and final visual QA. The historical session created 22 worker agents across base art, rows, cardinal anchors, direction rows, repair, three blind reviewers, and final review.

Concurrency reduced waiting, but dependencies remained strict: approve rightward travel before choosing the leftward strategy; approve cardinal anchors before direction rows; approve direction row 9 before row 10.

## 3. Identity from seven photos

The photos contributed full profile, belly and face, sleepy close-up, curled sleep, side profile, full belly, and loaf/back views.

Stable anchors:

- adult silver classic tabby;
- compact, sturdy build;
- round cheeks and large yellow-green eyes with dark outlines;
- warm pink nose;
- dark forehead M and stripes;
- strong black marble swirls on the flanks;
- striped limbs, pale chin and belly;
- long, very thick ringed tail;
- slightly sleepy, unimpressed expression.

Explicit exclusions were people, hands, a watch, a parrot, medical equipment, furniture, blankets, and every photo background. This prevented scene objects from becoming permanent props and lighting color from becoming coat color.

## 4. Style and canonical base

The selected style was a semi-realistic premium plush sticker: faithful face and markings, simplified readable fur shapes, a compact full-body silhouette, no clothing or props, and not excessively chibi.

The base image became the common identity reference for every row. Text alone was not sufficient to stabilize face, proportions, material, and palette. A magenta key was selected because it conflicted less with the silver-black subject and could be removed deterministically.

## 5. Nine standard states

The run generated separate coherent rows for idle, right travel, left travel, greeting, jumping, failure, waiting, active task work, and review. `running` used focused work behavior rather than literal travel. Each row was generated as one motion family and then deterministically extracted into 192×208 cells.

Visual generation owned pose and identity. Pillow scripts owned geometry, alpha, assembly, previews, and reports.

## 6. Major failure: the left-travel row

An early derived left row contained:

- a hard crop in frame 2;
- a duplicate cat head in frame 7;
- overlapping image fragments;
- broken structure that was much more visible in the GIF than in isolated frames.

The fix was not a one-cell patch. The complete eight-frame left row was regenerated, re-extracted, and re-reviewed. Mirroring is therefore an optional optimization, never a default guarantee.

## 7. Sixteen look directions

Four cardinal anchors came first: up, right, down, and left. The first coherent eight-direction family covered `000–157.5`; only after it passed did the second family cover `180–337.5`.

Direction was judged through pupils, eyes, nose tip, chin, head, and ear perspective. Initial continuity analysis warned about:

- `135 → 157.5`;
- `157.5 → 180`;
- `247.5 → 270`;
- `337.5 → 000`.

The `157.5 → 180` transition showed a visible scale pop. The complete row containing `180` was regenerated to restore shared scale, baseline, and identity. A direction row is a coherent loop family; patching a single cell breaks that contract.

## 8. Three independent blind reviews

Labeled images bias the reviewer. Randomized A/B sheets therefore hid angles and answers. Three isolated reviewers classified horizontal cells as screen-left, screen-right, or ambiguous, and vertical cells as up, down, or ambiguous. Results were combined by majority vote.

All 14 A/B axis pairs matched expectations. The labeled semantic review also recorded `pass` for all 16 directions. Independent unlabeled review turned direction from an intention into observable evidence.

## 9. Magenta edge contamination

Semi-transparent fur edges absorbed the key color. Hard deletion would damage fur, while no cleanup would produce colored fringes.

The final edge-local despill:

- identified boundary pixels pointing toward the known key;
- extended clean interior RGB outward;
- preserved alpha exactly;
- cleared hidden RGB under fully transparent pixels;
- ran once as a deterministic final step.

It adjusted 107,418 pixels, decontaminated 96,506 pixels, rejected zero pixels, preserved alpha, and left zero transparent-RGB residue. Final v2 validation had no errors or warnings.

## 10. Pause and resume

The user paused to charge the computer. The run resumed without loss because selected outputs, job state, extracted frames, assembly, and QA reports were persisted as files. No essential artifact existed only in chat memory.

Long visual workflows should be resumable from validated artifacts, not from an agent's unsupported claim that a step was complete.

## 11. Technical ID versus display name

The early technical ID was `yinbao`; the user later chose the display name Layue Didi. The display field changed while the directory and technical references remained stable. Machine identity should be stable; human-facing names may evolve.

## 12. Acceptance

The installed package passed:

- manifest and version checks;
- exact atlas geometry;
- nonempty used cells and transparent unused cells;
- nine GIF reviews;
- labeled 16-direction semantics;
- three blind reviewers and majority consensus;
- neighbor continuity review;
- despill and hidden-RGB checks;
- a second validation at the installed location.

The pet passed because identity, anatomy, state meaning, geometry, transparency, continuity, and privacy all held—not merely because the artwork was attractive.

## 13. Reusable principles

1. derive identity anchors before naming a species;
2. explicitly exclude scene content;
3. record body structures that must not be invented or cropped;
4. map fixed states to authentic movement;
5. use one canonical identity reference across rows;
6. repair coherent rows rather than isolated cells;
7. keep generative visuals separate from deterministic geometry;
8. validate alpha and edge color separately;
9. use independent blind direction review;
10. persist every validated stage for pause and resume;
11. separate stable technical IDs from display names;
12. publish sanitized outputs, not photo libraries or sessions.

These principles transfer to parrots, turtles, fish, snakes, and insects. Identity anchors and natural mechanics change; evidence, constraints, coherent-row repair, and independent acceptance remain the same.
