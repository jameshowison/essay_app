# Axolotl celebration sprites: construction spec

December 18, 2026

## Overview

The set is 12 animated SVG sprites: 4 axolotl color morphs × 3 celebration poses, built to praise a grade 4–5 student for organizing essay sections. Every sprite is assembled from one shared axolotl body and one gill cluster, recolored through 8 CSS custom properties, with a per-pose face, background and props layered on top.

All artwork is original and uses only flat shapes: no gradients, filters, raster images or external assets. The memes it riffs on (Math Lady, mind blown) are referenced by concept only; never trace or reproduce the source footage, a real person's likeness, or a branded character.

| Pose | Meme it riffs on | Message |
| --- | --- | --- |
| Calculating | Math Lady floating equations | intro + body + conclusion = essay |
| Mind blown | Mind-blown head explosion | Every paragraph in the right place |
| Dancing | Generic celebration | Sections organized |

## Canvas and coordinate system

Each sprite is one `<svg viewBox="0 0 200 170">`. Origin is top left; y grows downward.

| Element | Anchor | Size |
| --- | --- | --- |
| Background card | (0, 0) | 200 × 170, `rx=8` |
| Head | center (100, 88) | ellipse rx 35, ry 25 |
| Body | center (104, 124) | ellipse rx 30, ry 17 |
| Left gill cluster | (68, 78) | 3 fronds, ~28 px long |
| Right gill cluster | (132, 78), mirrored | same as left |
| Eyes | (82, 84) and (118, 84) | r 3.5, or r 6.5 when startled |
| Mouth | centered on x 100, y 96–106 | varies by pose |
| Tail | from x 126 to tip at x 178 | points right |

Keep the head wider than it is tall (about 1.4 : 1) and the eyes far apart near the head's upper edge: those two cues, plus the gills, are what read as axolotl at small sizes. Keep the face in the band y 78–108 so props above the head never cover it.

## Color morph tokens

Each morph is 8 CSS custom properties set in the `style` attribute of the sprite's root `<svg>`. Shared parts read them as `style="fill:var(--skin)"` (use the `style` form, not a `fill=` attribute, so the values inherit into `<use>` copies).

| Token | Paints | Leucistic | Wild type | Golden albino | Melanoid |
| --- | --- | --- | --- | --- | --- |
| `--skin` | head, body, legs, tail | #F4C0D1 | #6E7B45 | #FAC775 | #3A3F4A |
| `--light` | dorsal fin fill | #FBEAF0 | #97A86A | #FAEEDA | #5E6472 |
| `--line` | fin edge, tail line, toes | #ED93B1 | #4E5A2E | #EF9F27 | #2C2C2C |
| `--gill` | gill fronds | #D4537E | #8A4B5E | #E8836B | #5A4670 |
| `--eye` | pupils | #2C2C2C | #1A1A1A | #D4537E | #111111 |
| `--ring` | iris ring | transparent | #EF9F27 | transparent | #B3B3B3 |
| `--mouth` | mouth, closed-eye arcs | #72243E | #2E3518 | #854F0B | #C9C2D6 |
| `--cheek` | blush ovals | #ED93B1 | #8C9A5E | #F0997B | #555B68 |

On dark morphs, `--ring` and a light `--mouth` keep the face readable; check any new morph the same way.

## Shared parts

Three `<defs>` groups make every axolotl. Draw order, back to front: left gills, right gills, body, then the face.

1. Gill frond `#fr`: one feathery branch pointing left from its origin.
    - Stalk: `M0 0 L-24 0`, stroke `--gill`, width 3.5, round caps.
    - Filaments: pairs of 4 × 5 px ticks at x = −8, −14, −20 (`l-4 -5` and `l-4 5`), stroke `--gill`, width 2.
2. Gill cluster `#gl`: upper `rotate(32)`, middle `translate(-2 6)`, lower `translate(0 12) rotate(-30)`. Left cluster at `translate(68 78)`; right at `translate(132 78) scale(-1 1)`.
3. Body `#bd`, in order:
    - Dorsal fin `M116 112 Q150 94 178 124 Q152 110 124 118 Z`, fill `--light`, 0.8 stroke `--line`.
    - Tail `M126 118 Q160 112 176 126 Q158 138 126 134 Z`, fill `--skin`.
    - Ventral fin line `M120 130 Q156 148 178 128`, 0.8 stroke `--line`.
    - Body ellipse (104, 124) rx 30 ry 17, `--skin`.
    - Legs `M84 132 l-8 10` and `M116 134 l6 10`, `--skin`, width 7, round caps; three 2 px `--line` toe ticks per foot.
    - Head ellipse (100, 88) rx 35 ry 25, `--skin`.

## Poses

| Pose | Background | Props | Gill class | Face |
| --- | --- | --- | --- | --- |
| Calculating | #E1F5EE | Floating labels in #085041, 11 px: intro (8,22), body ¶1 (140,22), conclusion (70,18), body ¶2 (6,118), body ¶3 (142,160), "= essay!" (10,160, 12 px, 500) | `w` | Eyes r 3.5 `--eye`, 1.5 `--ring` stroke, white highlight; mouth `M88 99 Q100 102 112 99` |
| Mind blown | #EEEDFE | #EF9F27 bursts `M100 48 v-28`, `M78 54 l-16 -20`, `M122 54 l16 -20`; #7F77DD dots (58,28), (144,26), (100,12) | `w2` | White eyes r 6.5, #2C2C2C outline, `--eye` pupils r 2.5; mouth ellipse (100,100) rx 6 ry 6.5 |
| Dancing | #E6F1FB | Two staggered confetti sets, 6 × 10 rects | `w2` | Closed eyes `M78 85 q4 -5 8 0`, `M114 85 q4 -5 8 0`; smile `M82 96 Q100 110 118 96`; cheeks (74,95), (126,95) rx 4.5 ry 3 |

## Animation

| Class | Keyframes | Duration | Applied to |
| --- | --- | --- | --- |
| `w` | rotate −7° ↔ 7° | 0.9 s | gill cluster inner group (calm) |
| `w2` | same | 0.45 s | gill cluster inner group (excited) |
| `f` | translateY 0 ↔ −8 px, opacity 0.35 ↔ 1 | 2.4 s, delays 0–2 s | floating labels |
| `b` | scale 0.3 → 1.4, fade in/out; origin (100, 60) | 1.6 s, 2nd set +0.4 s | bursts and dots |
| `d` | translateY 0 ↔ −10 px, rotate −4° ↔ 4°; origin (100, 120) | 1 s | whole axolotl |
| `cf` | translateY −20 → 170 px | 2.2 s linear, 2nd set +1.1 s | confetti |

Wrap each gill cluster as `<g transform="translate(68 78)"><g class="w"><use href="#gl"/></g></g>` so the rotation pivots at the gill root. Mirror the right cluster on the outer group only.

## Extending the set

A new pose reuses `#gl` and `#bd` and adds a background, props, a gill speed and a face. A new morph is a new set of the 8 tokens. `generate.py` builds every file from the tables above; add a morph or pose there and rerun.

- Keep the axolotl cues: wide head, wide-set small eyes, three feathery fronds per side, finned tail, stubby feet.
- Flat fills only. Strokes 0.8–4 px.
- Props stay out of the face band (y 78–108).
- SVG text is 11–12 px, sentence case, about essay skills.
- Riff on meme concepts, never their imagery.
- Check face contrast on dark skins.
- Give every sprite `role="img"` and a `<title>`.
