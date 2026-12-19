# Grow Your Essay — sorting game: design (locked 2026-12-18)

An iPad game that teaches essay structure. Mixed-up sentences are dragged into
color-coded slots until a paragraph, then an essay, is rebuilt. It grew out of the
"Grow Your Essay" poster; the poster's colors and logic carry over.

Visual reference (storyboard canvas): https://claude.ai/artifact/CFUjk9MVXPwH3XnpiuN38f
— chosen designs at the top, set-aside options below. A snapshot of its files is
in `design/storyboard/` (see its README for which frame is which).
The original poster's colors and logic are fully incorporated here; it isn't needed to build.

This document fixes the **design**. Technology is covered in TECH_GUIDE.md.

## Chosen — at a glance
| Area | Chosen | Where |
|---|---|---|
| Tablet play screen | **Layout C**: one paragraph at a time; essay map column on the left, order strip with arrows on top, sentences running together at real length, pile on the right | §3 · canvas "CHOSEN · iPad" |
| Sentence names | Only in the order strip (`Topic → Detail → …`) and empty slots; never inside the running paragraph | §3 |
| Levels | Six: Color match → Name the sentence → Body paragraphs → Conclusion → Whole essay → Mix-up | §4 |
| Feedback | Bounce-back + hint (no red X); quick cheer GIF per paragraph; bigger GIF + Read it to me per level | §5 |
| Phone, landscape | **Phone C**: focus pane on **top**; squashed essay map (bars only); strip names only the next slot; sentences shortened **only when the paragraph won't fit**; pile of one-line chips, the one in focus outlined with a grip, the rest greyed; no hidden drawers | §3a · canvas "CHOSEN · Phones" |
| Phone, portrait | Same regions stacked, same squashed essay map beside the paper, focus pane at the **bottom**; tap a card to read it, drag it up | §3a — designed; **open:** ship both orientations or one |
| Structure | Templates built in a grown-up slot builder; colors auto by family | §7 |
| Authoring | Exported file → any AI agent → imported file, validated with a preview | §8 |

---

## 1. Audience and device
- Kids in upper elementary / middle school. A few kids may share one iPad.
- iPad, landscape, touch drag. Touch targets ≥ 44 px.
  *(2026-12-18: the app will also run on phones, Android, desktop and web;
  see TECH_GUIDE.md §1–2. Layout C below is the tablet layout; the phone
  layout is §3a.)*
- Grown-ups (parent or teacher) set up content in a hidden grown-up mode.
  *(2026-12-18: findable, not hidden, with an undoable log of every change;
  see TECH_GUIDE.md §4.1.)*

## 2. Look
- Poster's **bold / bright** palette, Fredoka headings, Atkinson Hyperlegible body,
  warm paper background (#F6F1E7 / #FFFDF7), ink #1F2328.
- **Color means sentence type, and nothing else.** Other emphasis uses weight,
  outline or glow — never a new color (e.g. Level 3 clues are bold only).
- Families: intro types = warm, body types = cool, conclusion types = purple.

## 3. Play screen (layout C)
One paragraph at a time.

- **Left column — the essay.** One button per paragraph, each a vertical stack of
  bars, one bar per slot, in slot order.
  - finished paragraph: solid bars at each sentence's real length, plus a check
  - current paragraph: dark outline; the next slot's bar glows
  - not started: dashed full-width bars
  - tapping a paragraph jumps to it
- **Top of the paper — the order strip.** Horizontal pills joined by arrows:
  `Topic → Detail → Commentary → Wrap-up`. Placed = solid color; next = pale with
  glow; later = pale dashed.
- **The paper.** Placed sentences **run together as one paragraph** (first line
  indented), each a highlight only as long as its real text, wrapping like the
  poster. Transition-word "tips" show in the type's darker shade. Empty slots are
  uniform dashed rectangles below the text; the next one glows. On drop, the
  rectangle morphs into the sentence's highlight at its true length.
- **The pile (right).** Sentence cards, slightly rotated; the dragged card lifts.
- No labels inside the running paragraph (tried; too busy). Names live in the
  order strip and the empty slots.

### 3a. Phone layout (small screens, landscape) — chosen 2026-12-18
Designed against the smallest target, iPhone SE landscape (667 × 375). Storyboard
frames "Phone C" on the canvas. Same regions as layout C, squeezed, with **no
hidden drawers**: everything stays on screen, so it feels like the iPad.
- **Top bar:** one line — back, title, level, progress, hint (icon).
- **Focus pane (top, under the bar).** Shows one sentence in full: the card she
  has picked up (she can drag from the pane or the card), or a placed sentence she
  tapped, in its color with its type name, plus read-aloud. Idle: "Touch a
  sentence to see it all." On top rather than bottom, where it is easy to ignore.
- **Essay map:** thin color bars only, no words (suggestive); current paragraph
  outlined. Tap to jump, as on the iPad.
- **Order strip:** small color pills with arrows; only the next slot shows its
  name, the rest are color only.
- **Paper:** placed sentences run together as one paragraph. **Shortening is
  dynamic:** full text while the paragraph fits; when it doesn't, the longest
  placed sentences shorten to their first words + "…" first. Recognising the
  sentence and seeing that sentences don't start new lines matters more than
  the full text. Empty slots are slim colored rectangles without words.
- **Pile:** a column of one-line chips (first words + "…"), white. Picking one
  up outlines it, adds a grip (the drag indicator, also in the focus pane) and
  shows it in the focus pane; the other chips grey out so it's clear which one
  is in focus.
- **Portrait phones (candidate, may ship alongside landscape):** same regions
  stacked — bar, then the same squashed vertical essay map beside the paper,
  pile as a 2-column grid, and the
  **focus pane at the bottom** by the thumb. Tap a short card to read it in
  full below, then drag the card up into the glowing box. Canvas frames
  "Portrait". In landscape the focus pane stays on top.
- **Celebrations:** the quick-cheer card lays out sideways (GIF beside the
  message) to fit the short screen.
- Tablet-sized space keeps layout C (§3); in between, the breakpoint choice is
  an implementation detail, but prefer the tablet layout whenever it fits.

## 4. Levels (all six apply to every template)
| # | Name | Cards | Slots / strip | Extra |
|---|------|-------|---------------|-------|
| 1 | Color match | colored | grey and named, with a job line; all take drops, in any order. A picked-up card's own box stays grey for 2.5 s (the child looks over the boxes, reading them), then fills with its color over 2 s and glows. Another box sends the card back: no hint, no mistake | coach line: pick up, its box lights up, read it |
| 2 | Name the sentence | white; turns its slot's color when placed correctly | colored, named, job line | |
| 3 | Body paragraphs | white; transition words **bold** (rest regular) | colored, named, job line | body paragraph(s) |
| 4 | Conclusion | white; transition words **bold** | colored, named, job line | the conclusion |
| 5 | Whole essay | white | colored, named, job line | pile also holds sentences for later paragraphs |
| 6 | Mix-up | white | colored, named, job line | "Doesn't belong" bin; distractors borrowed from another essay using the **same template** |

Levels 1–2 use the first paragraph of the template; Level 3 uses every body
paragraph, one at a time; Level 4 the conclusion; Levels 5–6 the whole
essay. Level 6 needs ≥ 2 essays on that template.

Decided 2026-12-18 (owner's iPad playtest): the Conclusion level was added
between Body paragraphs and Whole essay. **Every box names its type and job
in every level** on the tablet, to re-teach the types (Levels 4–5 used to
show numbers only). The **thesis is pinned** above every body paragraph and
the conclusion, so a child can tie each back to it.

## 5. Feedback
- **Wrong drop:** card slides back to the pile; a hint bubble explains the
  sentence's job. No red X, nothing lost except stars. Hint can be read aloud.
  - Default hint is built from the type's job ("This one explains why it matters…").
  - Any sentence may carry a custom hint written by the grown-up / AI.
  - For **order-matters** slots, the grown-up's reason is the hint when she swaps them.
- **Paragraph done:** quick cheer — a short GIF, "Body 1 done!", the paragraph's
  colors, its **star sentence** (Intro: the thesis; Body: the topic
  sentence; Conclusion: the restated thesis) with why it matters, and "On to
  …" button. On the Whole essay level, a later paragraph's sentence left in
  the pile is cheered and named ("You didn't fall for it! That one is Body
  1's topic sentence.").
- **Level done:** happens **on the play screen**, with the finished
  paragraph(s) in place on the paper, so a grown-up can ask the child to
  read it back. The cheer, stars and star sentence take the pile's place;
  **Read it to me** (iPad voice), Play again and Next level sit in a bar.
  The last paragraph gets no separate quick cheer. (2026-12-18; there used
  to be a separate level-done screen.)
- **Undo** (top bar) takes back the last right drop or binning: the sentence
  returns to the pile, so a grown-up can ask about it again. Mistakes made
  since still count. It works from level done too: the finished paper goes
  back to play with the last sentence in the pile; stars already earned
  stay. (2026-12-18)

### Reasons and creatures (2026-12-18, owner)
- At the end of the intro (Levels 2, 5, 6) the child **swipes a highlighter**
  over each reason in the thesis, then **picks a creature** for it (🐞 🐳 🦋
  🐌 🦔 🦖 🐧 🐠; not the avatars). The marks are grey: color means type.
  "Show me" marks the next reason. Creatures are saved per child per essay.
- In each body paragraph (Levels 3, 5, 6) the creatures sit in the pinned
  thesis. The paragraph **starts with a well**: the child first drags in
  the creature of the reason this paragraph backs up (reason k ↔ body
  paragraph k), so they know which topic sentence to look for. No box
  glows until it matches; then the well sits by the topic sentence.
  A matched creature turns grey and can't be dragged again, so on Body 2
  the child sees which reason is left. The creature also appears on that
  paragraph's tile in the essay map.
- Once the creatures are chosen, the cheer's star sentence (the thesis)
  shows them by their reasons, before the child moves on.
- Essays list their `reasons` word for word, in thesis order.
- **Ordered repeats** ("Background 1", "Background 2") are numbered, with a
  "then" arrow between their boxes and a dark arrow between their pills.
  The two-Background personal intro is ordered: "Tell it in the order it
  happened."
- The conclusion pins the **hook and the thesis** (in intro order); the
  closing echoes the hook. The conclusion **fills closing thought first,
  then restated thesis, then reflection** ("Find the closing thought first:
  it echoes your hook."), so the child matches the easier echo before the
  restated thesis. All its boxes show; only the next one glows, and the
  finished paragraph reads in essay order. (2026-12-18, owner)
- The pile scrolls with a visible bar; cards lift only on a sideways drag.
- GIFs: a **curated set stored in the app** (offline, nothing unexpected);
  grown-ups can add their own.
  *(2026-12-18: replaced by the **axolotl celebration sprites**, drawn in
  the app: dancing after a paragraph, mind blown after Levels 1–3,
  calculating after the whole-essay levels. Each child keeps one color morph. The logo
  is a variant of the pink leucistic calculating sprite. See
  `design/axolotl-sprites/`.)*

## 6. Progress (per child profile)
- Simple profile picker (name + avatar); each child has their own progress.
- **Stars** 1–3 per essay × level (from number of wrong drops; thresholds TBD).
- **Locking:** level N+1 of an essay opens when level N is finished.
- **Shelf** of finished essays to reread or hear again.

## 7. Templates — the slot builder (grown-up mode only)
Different teachers name and order things differently, so structure is data, not code.
A **template** defines:
- **Paragraphs:** any number, ordered, each with a name ("Intro", "Body 1"…) and
  a family (intro / body / conclusion) that drives color.
- **Sentence types:** name, short job line, family. Types can be renamed and new
  ones added (e.g. Counterclaim). Color is **auto-assigned** as the next unused
  shade in the type's family, so warm/cool/purple always holds.
- **Slots per paragraph:** ordered list of types; repeats allowed (two Details).
  Optionally a **fill order** (which box the child fills first) with a coach
  line saying why; the poster's conclusion uses one.
- **Same-type ordering:** per paragraph, repeated types are either
  interchangeable (default) or **order matters**, in which case the grown-up must
  give a reason (shown as the hint).
- Single-paragraph frameworks (PEEL, RACE, etc.) are just templates with one paragraph.
- The poster's 4-paragraph structure ships as the default template.

**Essays** belong to a template: a topic title plus one sentence per slot, each
optionally with a transition "tip" (the lead words shown in the darker shade and
bolded in Level 3) and a custom hint.

Kids never see the builder.

## 8. Authoring with an AI agent
Grown-ups don't type everything in. The app **exports a file** (shared via
AirDrop / Files / email) containing:
- the template(s) and any existing essays,
- plain-language instructions describing the format and the rules above,
  so any capable AI agent can help the grown-up design a template or write essays.

The grown-up works with the AI, then **opens the AI's result file back into the
app**. On import the app validates it (every slot filled, types exist, order-matters
reasons present, etc.), shows a preview, and lists any problems in plain words
before anything is saved. The file format is versioned and documented.

## 9. Considered and set aside
Kept on the canvas (bottom section) so the reasoning isn't lost. Don't revive
these without asking.
- **iPad layout A** (paper + side tray) and **layout B** (poster-style run-on
  paragraph with a card row along the bottom): C won for showing one paragraph
  at a time with the least on screen.
- **Name tags inside the running paragraph:** too busy.
- **Vertical order labels** aligned to each sentence's line: the horizontal
  strip's consistency and arrows read better.
- **Yellow highlight for Level 3 transition clues:** colors are only for
  sentence types; clues are bold instead.
- **Phone A** (everything squashed, pile as a flip-through deck) and **Phone B**
  (slide-out trays for the essay map and pile): hidden drawers felt unlike the
  iPad; Phone C keeps everything on screen.
- **Focus pane at the bottom in landscape:** the bottom of a wide, short screen
  tends to be ignored; it stays on top there (portrait puts it at the bottom).
- **Always-shortened sentences:** replaced by shortening only when the
  paragraph won't fit.

## 10. Parked / not decided
- Tree "see it grow" reward (parked, not rejected).
- Phones: ship both portrait and landscape, or one.
- Storage, sync, sharing between devices: see TECH_GUIDE.md.
- Star thresholds; the exact curated GIF set.
- Starter content: libraries, school uniforms, "About me: violin" from the
  poster seed the default template; the libraries/uniforms/violin examples only
  have one body paragraph, so a second body paragraph (and a second background
  sentence if kept) must be written.
