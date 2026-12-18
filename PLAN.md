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

## From the owner's iPad playtest (2026-12-18)

Transcripts: `docs/feedback/2026-12-18-voice-memos.md` (memo numbers below).
Memo 32 (a pile card wiggling after a right drop) is fixed.

- **Teach at the moment of success.** Level done could say something about
  the sentences just placed, e.g. that the thesis is the most important
  (26). On Level 4, a later-paragraph card left in the pile is a win to
  celebrate and name: "that one was a topic sentence" (31).
- **Is the level-done screen needed?** Celebrate on the paper, with the
  sentences in place, so a parent can ask the child to read it back (27).
- **Show the thesis above body paragraphs**, so a child can tie each body
  paragraph to it (28).
- **A Level 3.5 for the conclusion** before the whole essay (29).
- **Names in Level 4's boxes.** Level 4 shows numbered boxes only, by
  design (DESIGN.md §4), and the owner missed "Hook" on the yellow box and
  wanted reminders in the numbered boxes (30, 33). Perhaps a faint name in
  the box, or name on tap.
- **Reflection's color** "feels green; should be closer to blue" (34). In
  the code Reflection is the conclusion family's purple (#7C3AED); teal is
  Commentary. Check on the iPad which box looked green.

## Decided 2026-12-18 (owner)

- Bright storyboard colors, not the example file's pastels.
- Level 3, "Body paragraphs", plays every body paragraph, one at a time.
- The Level 4/5 pile mix (one later sentence, two distractors per
  paragraph) stays, and so does mixing personal essays into Level 5.
- The star thresholds (0 wrong = 3, 1–2 = 2, more = 1) are fine for now.
- Axolotl sprites instead of GIFs. The logo is the leucistic calculating
  axolotl (docs/design/axolotl-sprites/README.md, "In the app").

## Questions for the owner

- Web read-aloud is hidden when the browser runs on Linux, because the
  adaptive check reads the platform.

## Not yet checked

- Android, Windows and Linux builds (Linux and Windows need their own
  hosts). The web build compiles; it hasn't been run in a browser yet.
