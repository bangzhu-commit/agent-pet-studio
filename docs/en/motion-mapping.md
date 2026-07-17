# Anatomy and motion mapping

Codex v2 uses fixed state names, but those names describe product semantics. They do not require every animal to perform the same physical action.

| State | Product meaning | Species-neutral expression | Avoid |
|---|---|---|---|
| `idle` | quiet companionship | breathing, blinking, feather or fin motion, antenna scanning, shell peeking | travel, greeting, work |
| `running-right` | rightward desktop travel | walking, running, hopping, crawling, slithering, swimming, flying | wrong direction, crop, speed lines |
| `running-left` | leftward desktop travel | a coherent left-facing travel cycle | blind mirroring of asymmetric anatomy |
| `waving` | greeting or attention | wing movement, nod, tail movement, raised paw, antenna motion, peek | invented arms or floating gesture marks |
| `jumping` | rise and return | leap, flutter, rise, stretch, brief lift, shell extension | floor shadows or impossible lift |
| `failed` | blocked, cancelled, or disappointed | lower head, retract, fold wings, rest, sink, coil, lower antennae | detached X marks, text, loose effects |
| `waiting` | needs approval, help, or input | attentive gaze, head peek, tilt, hover, pause swimming | an ordinary idle copy |
| `running` | task in progress | focused observation, scanning, quick antennae, continuous fin movement | literal locomotion |
| `review` | inspect completed work | gaze, head or body turn, a deliberate pause | new props such as documents or magnifiers |

## Choosing a look mechanism

For flexible heads and necks, combine eyes, nose or beak tip, head, and neck. For limited head rotation, use body direction, fins, antennae, or a small posture change. For long bodies, use the head end, body curve, and coil center while keeping markings continuous. For radial or multi-limbed anatomy, define a natural aiming feature such as eye stalks or antennae and keep part counts stable.

The four cardinals are hard gates:

- `000`: up;
- `090`: screen-right;
- `180`: down;
- `270`: screen-left.

Diagonals must show both horizontal and vertical components. Never create impossible joints or additional limbs merely to exaggerate a direction.

## Continuity

Review the 16 directions clockwise:

- no visible scale pop between neighbors;
- a stable baseline and center of mass;
- markings and appendages do not switch sides;
- `337.5 → 000 → 022.5` closes naturally;
- `157.5 → 180 → 202.5` does not resize;
- no semantic reversal inside a quadrant.

If one direction fails, regenerate the complete eight-frame row that contains it. A one-cell patch usually breaks shared style, scale, and edges.

## Mirroring

Mirror directional travel only when the body, markings, and appendages are sufficiently symmetric, no one-sided feature would reverse, and the approved source row is already valid. Always review every mirrored frame. The Layue Didi case produced crops, a duplicate head, and fragments, so the full left row was regenerated.
