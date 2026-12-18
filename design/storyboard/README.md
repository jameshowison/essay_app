# Storyboard (design reference)

Copy of the claude.ai Design canvas "Essay sorting game storyboard":
https://claude.ai/artifact/CFUjk9MVXPwH3XnpiuN38f

Snapshot taken 2026-12-18 (canvas version `1797619235-1769`). The live canvas
is the place to view and edit; these files are kept in git so the design travels
with the code. `../../DESIGN.md` is the source of truth for decisions — the
frames illustrate it.

**These are not app code.** Each `*.dc.html` is a static canvas artboard; it
loads `./support.js` from the claude.ai canvas runtime, so it won't render when
opened on its own. `canvas.json` places the frames on the board.

## What's what

**Chosen**

| Frame | File |
|---|---|
| iPad play screen (layout C) | `LayoutC.dc.html` |
| 1 · Home | `Story1Home.dc.html` |
| 2 · Level 1: Color match | `Story2Level1.dc.html` |
| 3 · Level 2: Name the sentence | `Story3Level2.dc.html` |
| 4 · Level 3: One paragraph | `Story4Level3.dc.html` |
| 5 · Level 4: Whole essay | `Story5Level4.dc.html` |
| 6 · Level 5: Mix-up | `Story6Level5.dc.html` |
| 7 · A wrong drop | `Story7Oops.dc.html` |
| 7b · Paragraph done: quick cheer | `Story9Cheer.dc.html` |
| 8 · Finished | `Story8Done.dc.html` |
| Phone landscape · focus pane on top | `PhoneC1.dc.html` |
| Phone landscape · shortened only when it won't fit | `PhoneC2.dc.html` |
| Phone · paragraph done | `PhoneCheer.dc.html` |
| Phone portrait · tap a card, read it below | `PortraitP1.dc.html` |
| Phone portrait · drag the card up | `PortraitP2.dc.html` |

**Considered and set aside**

| Frame | File |
|---|---|
| iPad layout A · paper + side tray | `Main.dc.html` |
| iPad layout B · reads like the poster | `LayoutB.dc.html` |
| Phone A · squashed, deck pile | `PhoneA.dc.html` |
| Phone B · slide-out trays (3 frames) | `PhoneB1–3.dc.html` |

The example sentences are the libraries / school-uniforms essays from the
original "Grow Your Essay" poster.
