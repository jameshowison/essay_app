# Plan: open work

Pruned as items land. Decisions go in commit messages. The design is
`docs/DESIGN.md`.

## Prototype status (2026-12-18)

Built: the kid play loop on the tablet layout (C). That covers profiles,
home with essay and level choice, all five levels, wrong-drop bounce and
hint, quick cheer, level done with stars, Read it to me, locking, and
per-child progress saved on the device. Content is the owner's three
example essays.

## Next

- **Phone layout (Phone C, DESIGN.md §3a).** The play widgets are already
  separate, and drag and focus state sits above them (`PlayState.focusedCardId`
  is there for the focus pane). Still to do: the size breakpoint in
  `PlayScreen`, the focus pane, the squashed essay map (`EssayMap(compact:)`),
  the strip naming only the next slot (`OrderStrip(nameOnlyNext:)`), and
  shortening only when the paragraph won't fit (unit-test the measuring).
  The orientation question is still open.
- **Drop morph.** On drop, the dashed slot should morph into the sentence's
  highlight. Today the highlight just appears.
- **Slide-back animation.** A wrong card wiggles in the pile. It doesn't
  slide back from where it was dropped yet.
- **Shelf** of finished essays to reread or hear again (DESIGN.md §6).
- **Grown-up mode** (findable, with the undoable change log), the **slot
  builder**, and **AI-file export and import**. `lib/core/validate.dart`
  already holds the validator the import will use.

## Questions for the owner

- **Cheer GIFs:** the curated set isn't chosen. A confetti-and-sprout
  animation in the paragraph's colors stands in (`lib/ui/play/cheer.dart`).
- **Pale colors:** `example-essays.json` gives each type a `pastel` color.
  These differ from the storyboard's pale slot colors (e.g. Hook FFEE6E vs
  FFF2C0). The app uses the storyboard's. Colors aren't stored in content,
  since they are assigned by family.
- **Level 3 scope:** "body paragraph(s)". The app plays the first body
  paragraph only.
- **Level 4/5 pile:** the current paragraph's sentences plus one from a later
  paragraph (Level 5 adds two distractors per paragraph). Is that the
  intended mix?
- **Level 5 distractors** come from the first other essay on the template,
  personal essays included (violin mixed with libraries).
- **Star thresholds:** 0 wrong drops = 3 stars, 1–2 = 2, more = 1
  (`starsFor` in `lib/core/levels.dart`).
- Web read-aloud is hidden when the browser runs on Linux, because the
  adaptive check reads the platform.

## Not yet checked

- Android, Windows and Linux builds (Linux and Windows need their own
  hosts). The web build compiles; it hasn't been run in a browser yet.
