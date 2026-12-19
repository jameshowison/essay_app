# Bundled content

The templates and example essays the app ships with. Each file is plain JSON.
The app loads every file in these two folders, so no list needs updating.

- `templates/<id>.json`: one template, giving its sentence types and its
  paragraphs' slots (DESIGN.md §7).
- `essays/<id>.json`: one essay on a template.

The examples were converted on 2026-12-18 from the owner's
`example-essays.json` and `leveled-essays.json`.

Templates:

- `poster`: Intro (Hook, Background, Thesis), Body 1 and Body 2 (Topic,
  Detail, Commentary, Wrap-up), Conclusion (Restated thesis, Reflection,
  Closing thought).
- `poster-long-intro`: the same, with two Background sentences in the
  intro. The leveled personal essays use it.

Each template paragraph names a `spotlight`: its star sentence type and
a `why` line, shown when the paragraph is done. The intro's spotlight is
the thesis, pinned above the body paragraphs and the conclusion.

## Adding an example essay

Copy one of the files in `essays/` and give it a new `id`. The file name
should match the id. Then fill in one sentence per slot:

```json
{
  "id": "recess",
  "templateId": "poster",
  "title": "Why Recess Should Be Longer",
  "personal": false,
  "paragraphs": [
    [ { "text": "…hook…" }, { "text": "…background…" }, { "text": "…thesis…" } ],
    [ { "text": "First, …", "tip": "First," }, … ],
    …
  ]
}
```

- `paragraphs[p][s]` fills slot `s` of the template's paragraph `p`. For
  `poster` that means Intro (Hook, Background, Thesis), Body 1 and Body 2
  (Topic, Detail, Commentary, Wrap-up), then Conclusion (Restated thesis,
  Reflection, Closing thought).
- `tip` is optional. It holds the transition words, which must be exactly
  how `text` starts. The tip is drawn in the type's darker shade, and is
  bold on Level 3.
- `hint` is optional. It replaces the default hint shown after a wrong drop.
- `personal: true` marks an "about me" essay.
- `reasons`: the thesis's reasons, word for word and in the order the
  thesis gives them, one per body paragraph (reason 1 is what Body 1 backs
  up). The child marks them and matches each to its body paragraph.
- Optional, kept for later and not shown yet: `readingLevel` (`starter`
  age 10, `core` 11, `stretch` 12, `advanced` 12+), `ageTarget`, and
  `prompt` / `promptSource` (the writing prompt the essay answers).
- Level 6 (Mix-up) borrows sentences from another essay on the same
  template, so a template needs at least two essays.

`flutter test test/content_test.dart` checks every file: each slot is
filled, each tip is a prefix of its sentence, and every type exists.

Colors aren't stored here. They are assigned by family, in the order the
template lists its types (`lib/core/palette.dart`).
