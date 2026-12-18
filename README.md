# Grow Your Essay

A drag-and-drop game that teaches essay structure. Kids rebuild paragraphs,
then whole essays, by dragging mixed-up sentences into color-coded slots. It
grew out of the "Grow Your Essay" poster.

**Status:** prototype. The kid play loop runs on the tablet layout: profiles,
all five levels, hints, cheers, stars and locking. Grown-up mode, the phone
layout and AI authoring are next (see [`PLAN.md`](PLAN.md)).

## Running it

```bash
bash scripts/gen_build_info.sh     # once after a fresh clone: writes lib/build_info.dart
bash scripts/dev_run.sh macos      # or dev-ipad, chrome, ... (see CLAUDE.md)
bash scripts/test_all.sh           # format, analyze and every test
```

Example essays live in [`assets/content/`](assets/content/README.md), one file
each, so adding one means adding a file.

- [`docs/DESIGN.md`](docs/DESIGN.md): what the app does (locked design: levels,
  layouts for tablet and phone, feedback, templates, authoring with an AI
  agent). The source of truth.
- [`docs/TECH_GUIDE.md`](docs/TECH_GUIDE.md): how it will be built (Flutter for iOS,
  Android, macOS, Windows, Linux and web), with lessons carried over from an
  earlier app, plus the open questions.
- [`docs/design/storyboard/`](docs/design/storyboard/): a snapshot of the design
  canvas frames.

Building and testing with coding agents follows the
[flutter-agent-dev-loop](https://github.com/jameshowison/flutter-agent-dev-loop)
skill.

## Licence

GPL-3.0. See [`LICENSE`](LICENSE).
