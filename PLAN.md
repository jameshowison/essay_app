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

## Decided 2026-12-18 (owner)

- Bright storyboard colors, not the example file's pastels.
- Level 3, "Body paragraphs", plays every body paragraph, one at a time.
- The Level 4/5 pile mix (one later sentence, two distractors per
  paragraph) stays, and so does mixing personal essays into Level 5.
- The star thresholds (0 wrong = 3, 1–2 = 2, more = 1) are fine for now.
- From the iPad playtest (memos in `docs/feedback/2026-12-18-voice-memos.md`),
  all built: six levels with Conclusion as Level 4 (saved stars for old
  Levels 4–5 move up); every box named in every level on the tablet; the
  thesis pinned above body paragraphs and the conclusion; a star sentence
  with why it matters in each cheer; a cheer for a later sentence rightly
  left in the pile; level done on the paper, not a separate screen;
  Commentary cyan-blue (#0EA5E9), not teal; the pile wiggle bug fixed.
- From the iPad notes (feedback_inbox, 2026-12-18), built: pile scroll
  bar and sideways-only card drags; Undo; the hook pinned on the
  conclusion; ordered repeats numbered with a "then" arrow; thesis reasons
  marked with a highlighter and creatures, matched to each body paragraph
  in a well. Design in DESIGN.md §5.
- Axolotl sprites instead of GIFs. The logo is the leucistic calculating
  axolotl (docs/design/axolotl-sprites/README.md, "In the app").

## Questions for the owner

- Web read-aloud is hidden when the browser runs on Linux, because the
  adaptive check reads the platform.

## Not yet checked

- Android, Windows and Linux builds (Linux and Windows need their own
  hosts). The web build compiles; it hasn't been run in a browser yet.
