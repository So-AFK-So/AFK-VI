# Indoor stand-ins skipped in bright / semi-open interiors (view counted as out of doors)

**Build:** ReVIctory 925ac0a (+ PR #9), release, FSR 4 quality 4K, frame generation on, Series X profile
**PC:** Ryzen 7 7800X3D, RX 9070 XT 16 GB, 32 GB DDR5, Windows 11

## Settings
`VICTORY_AMBIENT=1.0`, `VICTORY_AMBIENT_AIR=0.5`, `VICTORY_AMBIENT_ALPHA=0.5`, `VICTORY_REFLECT_STANDIN=1`, `VICTORY_REFLECT_STANDIN_MOST=0.75`.
`VICTORY_REFLECT_SKYLIT` and `VICTORY_AMBIENT_LOCAL_GATE` are on (the defaults).

## What I see
In interiors with bright windows or open doors (Jason's house by day, the boat hangar / Nagasaki Marine, the hangar cutscene with the seaplane), the problems the stand-ins fix in closed rooms are back:
- speckled blue-white floors;
- a glass tabletop glowing white-blue;
- white sparkles all over the frame, in the air and on faces;
- a blue veil;
- characters' eyes glowing white-blue in cutscenes (like capture-1 in docs/fork-ray-tracing.md).

## Live test (F1 → Lighting → Indoor reflections), same spot, camera still
| Change | Visible effect |
|---|---|
| Local outdoors gate off | none |
| Reflection limit (`STANDIN_MOST`) 0.75 → 0.00 | **none**: the glowing table and the speckles stay the same |

With the limit at 0 and still no change, the bound is not acting at all. The view (or place) is gated as out of doors / sky-lit (`sky_lit_of` × `outdoors_of`, or `sky_probe.w <= 0` returning 1), so the title's sky reflections are kept. In closed rooms the same settings work well.

## Screenshots
Attached: the hangar during gameplay (5826 draws), two hangar cutscenes (white sparkles, glowing eyes, a brown square smudge), and Jason's house living room (glass table, floor).

## Suggestion
Could the per-place gate weigh depth (near walls around the point) more than the bright window pixels, or expose the `LIT_FROM/LIT_TO` / `OUT_FROM/OUT_TO` thresholds as live settings so they can be tuned in place?
