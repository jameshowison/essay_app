# Grow Your Essay: technology and feature guide

Status: **draft, revised 2026-12-18 with the owner's answers (§9).** `DESIGN.md` is the source of truth for
*what* the app does. This file covers *how to build it*. It draws on lessons
from an earlier project by the same owner, the violin practice app Stringlings
(https://github.com/jameshowison/violin_practice_companion, called "the violin
app" below).

**Rules for the implementing agent**
- Reuse the violin app's **lessons**, not its code. Read a file there when this
  guide points to it. Don't copy modules across: that app is music-specific,
  much larger, and carries history this app doesn't need.
- Each item below is marked **Decided** (by the owner), **Default** (the
  guide's recommendation, fine to follow unless it causes trouble), or
  **Open** (ask the owner before building it).
- Anything this guide doesn't mention is *not* a requirement inherited from
  the violin app. When unsure, ask rather than import more.

---

## 1. Targets and stack

- **Decided: Flutter**, one codebase.
- **Decided: targets.** Every Flutter platform is in the plan:
  - **iPad** (primary) and **iPhone**
  - **Android** tablets and phones
  - native **macOS**, **Windows** and **Linux**
  - **web**

  All are real targets from the first commit. The violin app removed web and
  desktop late, because they had fallen behind; don't repeat that. Build and
  smoke-test every target from the start.
- **Decided: phones matter more than desktop windows.** A small phone is the
  hardest screen this app will meet. The phone layout ("Phone C") is
  designed in `DESIGN.md` §3a, against iPhone SE landscape (667 × 375) as the
  smallest target. **Open** there: whether phones ship in portrait, in
  landscape, or both.
- **Default: state management with Riverpod**, the current stable major
  version. (The violin app used 2.x with `StateNotifier`. Use the current
  API, not those older patterns.)
- **Default: no network code at all** (see §3.4).

## 2. Features across platforms

Before writing a feature, check it against this table.

"Mobile" below means iOS and Android, on tablets and phones. "Desktop"
means macOS, Windows and Linux.

| Feature (DESIGN.md §) | Mobile | Desktop | Web | Notes |
|---|---|---|---|---|
| Drag a card to a slot (§3) | touch | mouse/trackpad | mouse/touch | Use Flutter's own `Draggable`/`DragTarget`, which works for touch and mouse alike. No platform drag-and-drop plugin is needed: the drag never leaves the app. |
| Save profiles, progress, templates, essays, the change log (§4, §6, §7) | files | files | browser storage | All of it is small JSON. **Default:** a `Store` façade (§3.1) with an `_io` version (JSON files under `path_provider`'s application-support folder) and a `_web` version (browser storage). |
| Export the authoring file (§8) | share sheet (AirDrop, Files, Mail / Android share) | save dialog | browser download | Mobile: `share_plus`. Desktop: a save dialog. Web: a download. Keep all of this behind one façade. |
| Import the AI's file (§8) | "Open in" / Android "open with" + a file picker | file picker, and dropping a file on the window if cheap | file picker (bytes, no path) | Also offer **Paste from clipboard** on every platform, because chat apps often give back text, not a file (§5). |
| Read it to me (§5) | system voice | system voice on macOS and Windows; **Linux parked** | browser speech | `flutter_tts` covers iOS, Android, macOS, Windows and web, but not Linux. **Decided:** Linux is parked, so the button doesn't show there for now. Keep speech behind a façade so Linux can be added later. |
| GIF cheers (§5) | ✓ | ✓ | ✓ | `Image.asset` animates GIFs on every target. Bundle the curated set. Grown-up GIFs go through the `Store`. On web, browser storage limits may cap them, so **check this**. |
| Fonts (Fredoka, Atkinson Hyperlegible) | bundled | bundled | bundled | Bundle the `.ttf` files as assets, with their OFL licence. Don't use the `google_fonts` package: it downloads fonts at run time, and F-Droid builds must not depend on the network at run time. |
| Screen size and orientation (§1) | tablets: layout C. Phones: Phone C (`DESIGN.md` §3a) | resizable window | resizable tab | **Decided:** phones are the hard case, and desktop windows follow whatever works for phones and tablets. Build the play screen against layout breakpoints, not fixed iPad pixel sizes. Use the tablet layout wherever it fits; below that, Phone C. **Decided:** build the essay map, order strip, paper, pile and the phone's focus pane as separate widgets that either layout can place, with drag and focus state held above them, not inside one layout. Phone C's "shorten the longest sentences only when the paragraph won't fit" makes text measurement part of layout: unit-test it. |

## 3. Architecture conventions carried over

### 3.1 Platform code lives behind façades
The violin app's most useful structural rule, and here it matters from day
one because web is a real target:

- No `dart:io` in shared code. Platform work goes in `foo_io.dart` and
  `foo_web.dart`, selected by one façade `foo.dart` with a conditional import.
  The violin app's `lib/services/playback_service.dart` shows the pattern.
- No `kIsWeb`, `Platform.isX` or `TargetPlatform` checks in widgets or
  services. Platform differences in the UI live in one folder,
  `lib/ui/adaptive/`, which reads the platform from the theme. That lets a test
  render any platform with `ThemeData(platform: …)`.
- Every new plugin must support **every target** on pub.dev (iOS, Android,
  macOS, Windows, Linux, web). Otherwise it goes behind a façade, with a
  stated fallback for the missing platform.
- Every plugin must also be **open source with no proprietary Android
  dependencies** (no Play Services, Firebase or ML Kit). F-Droid refuses
  them (§7).

### 3.2 A pure-Dart core
Templates, essays, slot rules, level setup, star scoring and the import
validator are plain Dart with no Flutter import. They live in `lib/core/`, or
in a `packages/essay_core/` library if that ever pays off (start without one).
This makes most of the logic fast to unit-test. The same code defines the
authoring file format, so the validator the app runs is the validator the
tests check.

### 3.3 Write design invariants as tests
The violin app learned that an agent left to its defaults will "tidy up"
rules that matter, such as its fingering labels. So the owner wrote those
rules down and enforced them. This app's equivalents, from `DESIGN.md`:

- **Color means sentence type and nothing else.** Emphasis uses weight,
  outline or glow. **Default:** every color in the UI comes from one palette
  module keyed by sentence type. Add a test that fails if a widget file uses a
  color literal outside the theme.
- Auto-assigned colors keep the warm / cool / purple families (test it).
- No labels inside the running paragraph.
- Kids never reach the slot builder.

### 3.4 No network, enforced
Copy the *idea* of the violin app's `test/no_network_test.dart`: one test
fails if any file in `lib/` uses an HTTP or socket client, and another fails if
`pubspec.yaml` lists a networking, analytics or crash-reporting package. The
AI authoring loop needs no network either (§5).

### 3.5 Shipped content has a licence
Fonts, the curated GIFs and the starter essays each need a stated source and
licence. **Default:** list every bundled asset with its source and licence
in an `assets/catalog.json`. Add a test that every file under `assets/` is in
the catalog. That's a small version of the violin app's
`test/release_content_test.dart`.

## 4. Several children on one device (DESIGN.md §6)

The violin app added "players" late (`lib/services/players.dart`,
`docs/family/layers.md`). This app has profiles from the start, so take the
**concepts**, not the retrofit:

- **Sort every piece of stored data into a layer before building.**
  - **Shared:** templates, essays, the curated and added GIFs.
  - **Per profile:** stars, which levels are unlocked, the shelf, the last
    position.
  - **Device:** for example, whether grown-up mode was set up.

  Write this table down in the code's doc comments. In the violin app this
  table was what made the feature safe to build.
- **Key per-profile data by profile id from day one.** Don't copy the violin
  app's trick of leaving the first player's keys unprefixed. It only existed
  to avoid migrating an app that was already installed.
- A profile is an id, a name and an avatar (the violin app used a color plus
  initials). Removing a profile removes everything stored under its id.
- In the violin app, switching player was one tap, with no parent check. That
  fits here too, because kids pick their own profile.
- What does *not* carry over: per-player copies of view settings and "copy to
  all players". This app has no per-child view settings.

### 4.1 Grown-up mode and the change log
- **Decided: grown-up mode is findable, not hidden.** A parent must be able
  to find it in the interface. (This replaces "hidden grown-up mode" in
  `DESIGN.md` §1.)
- **Open, later:** whether to add a PIN, and if so how resets work. Don't
  build a PIN now. Leave room for one at the single entry point into grown-up
  mode.
- **Decided: every change made in grown-up mode goes into an undoable log.**
  If kids get in and mess things up, a parent opens the log and taps ✕ on any
  change to undo just that one. Logged changes include edits to templates,
  essays and GIFs, profile changes, imports from the AI file, and changes to
  settings. **Default** design:
  - Each entry records when, what kind of change, which item, and the item's
    state before and after. The log is append-only and lives in the `Store`.
  - Undoing an entry is itself a new log entry, so it can be redone too.
  - An AI import is **one** entry, even if it touched many items. Undoing it
    restores everything it changed. (This replaces the violin app's
    single-step Undo after an import.)
  - If a later change touched the same item, undoing the earlier change
    shouldn't silently erase the later one. Show the conflict in plain words
    and offer to undo both.
  - Deleting a profile keeps its progress in the log entry, so undoing the
    delete brings the progress back.
  - Kids' play (stars, unlocking, the shelf) is not logged. It isn't a
    grown-up change.
  - Test this in the pure-Dart core (§3.2): every kind of change, undone,
    must give back exactly the state before it.

## 5. Authoring with a chat agent (DESIGN.md §8)

The violin app built this loop twice: sending a piece to a chat app to edit
(`lib/services/agent_briefing.dart`, `assets/engine/agent_briefing.md`), and
asking an agent to align a recording (`lib/services/agent_alignment*.dart`,
`lib/screens/agent_reply_screen.dart`). Both are good models, and this app's
version is simpler. The lessons, in order of importance:

1. **The app never talks to an AI service.** It exports a file. The grown-up
   uses whatever chat agent they like. The app imports what comes back. So
   there is no API key, no account and no network code.
2. **The briefing is a maintained asset, tested against the code so it can't
   drift.** Keep it as a markdown asset (e.g. `assets/authoring_briefing.md`)
   with `{{slots}}` that are filled in at export time. In the violin app, a
   test fails if the briefing names an XML element that the importer doesn't
   handle (`test/agent_briefing_test.dart`). Here: **a test fails if the
   briefing names a field that the validator doesn't read, or if the validator
   reads a field the briefing never mentions.**
3. **One plain-text file, not a zip.** The violin app rejected zip bundles
   because phone chat agents can't rebuild them. **Default:** a single `.json`
   file. It holds a `format` name and a `version` integer, a `readme` field
   with the filled-in briefing (so the instructions travel *inside* the file,
   as DESIGN.md asks), then the templates and essays. Bump `version` only for
   a change an older app would misread.
4. **Give the briefing two ways in.** Some chat apps drop text that is sent
   alongside a file. So the violin app also put the briefing on the clipboard
   and in the share text. Do the same here, even though the file carries it
   too.
5. **Ask for a file back, but accept text.** The briefing asks the agent to
   attach a `.json` file. Many agents will paste a code block instead, so the
   app accepts a paste (§2) and pulls the JSON out of surrounding prose or
   code fences.
6. **Ids make the returned file an update, not a copy.** Every template and
   essay has a stable id. The briefing tells the agent to keep the ids, and to
   leave them off new items (the app assigns them). On import, an item whose id
   exists asks **Update** or **Add as new**, and Update can be undone. This
   came from feedback after a real agent session in the violin app.
7. **Validate, preview, then save** (DESIGN.md already says this). List
   problems in plain words aimed at the grown-up, with the item and slot they
   concern. Keep each message short enough that the grown-up can paste it back
   to the agent to fix. Save nothing until the grown-up confirms. The saved
   import goes into the change log as one entry (§4.1).
8. **Say exactly what the agent should and shouldn't change.** The violin
   briefing ends with "Rules for your reply": send the complete file, keep the
   ids, change only what's asked, and say in a sentence what changed.

**Open:** whether the export also offers a ready-made starting prompt, such as
"Help me write a new essay on ___ for this template".

## 6. Building and testing with agents

**The `flutter-agent-dev-loop` skill is installed in
`.claude/skills/flutter-agent-dev-loop/`.** It holds the full how-to:
scripts, templates and references. When the Flutter project is created,
follow its `references/project-setup.md` before writing features. Where this
section and the skill differ on general practice, the skill wins. This
section keeps what is specific to this app: the macOS window at iPad size
as the main loop, and the `importFile` / `exportTo` hooks for the authoring
file.

This is the largest body of lessons. The violin app's `CLAUDE.md`, its
`.claude/skills/` folder (`marionette`, `flutter-ios-native-verification`,
`ios-flutter-timing`) and `docs/building-with-agents.md` hold the full story.
What carries over:

### 6.1 The dev server loop
- Run `flutter run` as a **long-lived dev server fed through a fifo**, not as
  a one-shot command. Reload with `echo r`, restart with `echo R`, and read a
  log file. Hold the fifo's write end with a detached `sleep`, because each
  agent shell call is a new shell. Wrap all of it in a `scripts/dev_run.sh
  <device>` that kills only the run on its own fifo. Never `pkill` every
  Flutter process: that kills other sessions' runs too.
- **Stamp every build and read the stamp back.** A script writes the git hash
  and time into a gitignored `lib/build_info.dart`. Debug builds show it on
  screen. A stale build once cost the violin project 40 minutes and two false
  bug reports. Seeing `Reloaded 0 libraries` right after a stamp means the
  watcher is dead, so do a cold relaunch.
- Refer to devices **by name, never by UDID** (`dev-ipad` already exists on
  this Mac from the violin app).

### 6.2 Desktop makes the loop easier, so use it
The violin app was iOS-first, and much of its tooling worked around the
simulator. Here, **do most day-to-day UI work in the macOS build**, with the
window set to iPad landscape size (1194×834 logical for an 11″ iPad Pro). It
starts faster, has no simulator orientation bugs, and reading and writing
files is trivial. Then **check touch and layout on the `dev-ipad`
simulator** before calling a feature done. Check the phone layout on
`dev-iphone-se` (the smallest iPhone, Phone C's design target) and the
`dev-android` emulator.
Both already exist on this Mac from the violin app. Run a smoke test on
Linux, Windows and web regularly.

Android lessons from the violin app (its `CLAUDE.md`, "Android emulator"):
- Unlike on iOS, an agent *can* drive native Android UI (pickers, share
  sheets) with `uiautomator` + `adb shell input`.
- `flutter test` on a device uninstalls the app afterwards unless you pass
  `--no-uninstall`.
- Boot emulators through a script that records them, so they get shut down
  when the session ends. Left over, they slow the Mac to a crawl.

### 6.3 Seeing the running app
- **Marionette** (LeanCode's `marionette_flutter` + `marionette_mcp`) lets an
  agent read the widget tree, tap, drag, type and take screenshots. The violin
  app used 0.7.0, and **1.0.0 is now out.** Re-read its own bundled skill
  rather than trusting the violin app's overrides. Check whether it now
  reaches system UI, and whether it supports web. The violin pattern still
  applies: a thin project skill that loads upstream's skill from the pinned
  package, then adds project rules. Never vendor upstream's skill.
- **Debug-only extensions** (in `lib/debug/`, registered behind `kDebugMode`)
  give agents reliable hooks:
  - `resetUi`: back to the profile picker from any state, so every check
    starts from a known position.
  - `importFile(path)` / `exportTo(path)`: feed a file straight into the
    import handler, or write the export to a path. System pickers and share
    sheets are **native UI that no agent can drive**, so test the file path
    through these hooks, never through the picker.
  - Probably `setLevel` / `seedProfile` to jump to a state without playing
    through it.
- **Prefer reading widget text to taking screenshots.** Screenshots cost a lot
  of context. For something brief (the drop morph, a cheer), start a burst of
  screenshots *before* acting, or lengthen the animation in debug builds. Test
  timing logic in unit tests, and use screenshots for appearance only.
- When a check involves more than the Flutter UI, use the violin app's
  **four layers**: app UI, system UI, what the app believes, and ground truth
  (a file on disk, a log line). A feature counts as verified when every
  relevant layer agrees, with evidence for each.

### 6.4 Automated tests
- Riverpod tests use a `ProviderContainer` or `ProviderScope` with overrides,
  and `SharedPreferences.setMockInitialValues` (or a fake `Store`). See the
  violin app's `test/players_test.dart`.
- Widget tests set the screen to iPad landscape with `tester.view.physicalSize`
  and `devicePixelRatio`, and reset it in `addTearDown`. Test drags with
  `tester.drag` / `tester.timedDrag`. Add one test at a desktop window size
  too.
- **Golden-digest safety net.** The violin app digests every parsed fixture
  into one JSON snapshot, so a refactor that changes behaviour shows up at
  once (`test/migration_snapshot_test.dart`). Do the same here for "every
  template × level → the generated pile, slots and strip".
- One `scripts/test_all.sh` that runs everything, keeps going after a failure,
  and lists what failed.

### 6.5 Housekeeping the violin app learned the hard way
- **Keep the code `dart format`-clean from the first commit.** The violin repo
  never was, so the formatter turned a 3-line edit into 180 lines of churn,
  and agents had to be told never to run it. Start clean and keep it clean,
  and then formatting is safe.
- **`flutter install` doesn't rebuild**, and on a real iPad, installing with
  Flutter removes the developer-trust record. Build explicitly, then install
  over the top with `xcrun devicectl device install app`. The violin app's
  `scripts/device_install.sh` and its README section "Installing on a physical
  device" have the details. This matters once the app goes on the child's iPad.
- Keep dev-only entrypoints in `dev/`, never in `lib/`.
- **When written instructions don't stop an agent, change the environment.**
  The violin project turned off a plugin whose device tool kept getting chosen
  despite instructions not to use it. That plugin is
  `flutter-device-orchestrator`, and it doesn't know the fifo pattern. Don't
  use it here either.
- Optional, and only once parallel sessions actually happen: the violin app's
  session hooks (warn when a second session shares a checkout, stop that
  session's simulators at session end).

### 6.6 Documents
- `DESIGN.md` stays the design. Open work goes in a `PLAN.md`, pruned as items
  land. Decisions and wrong turns go in commit messages: say what was measured
  and what was rejected. The violin app found that this record mattered more
  than any document written up front.
- Keep `CLAUDE.md` to environment facts and agent traps, not app description.

## 7. Distribution

**Decided: aim for these channels, eventually.** It will take a while. None
of them blocks building the app, but the constraints below shape choices
made from day one.

| Channel | What it constrains early |
|---|---|
| **Mac App Store** | App Sandbox entitlements: user-selected file read/write for import and export. |
| **DMG download** (macOS) | Developer ID signing and notarization. |
| **F-Droid** | The strictest channel, so design for it from the start (below). |
| **Google Play** | The package id can never change after the first upload, so choose it once (**Open**). A personal developer account needs a closed test with 12+ testers for 14 days before production. Use Play App Signing, with the upload key kept outside the repo. |
| **Linux packages** | **Open:** which formats (Flatpak/Flathub, Snap, AppImage, .deb). No early constraint beyond plugins that build on Linux. |
| **App Store** (iPad, iPhone) | Assumed, since the iPad is the primary device. **Confirm.** |
| **Windows** | **Open:** how it ships (installer, MSIX, Microsoft Store). |
| **Web** | **Decided: no server costs.** The web build must be **static files with no backend**, which anyone can host (e.g. on GitHub Pages) and which can be served from a subpath (configurable `--base-href`). **Open:** how it will actually reach people. One option the owner raised is something that drops into a chat. Don't build towards any one of these yet. |

**F-Droid, from the violin app's `docs/fdroid.md`:**
- No proprietary dependencies (§3.1). Run a check that
  `./gradlew :app:dependencies` lists nothing matching `gms|firebase|mlkit`.
- **Pin the Flutter version in the repo** (the violin app uses `.fvmrc`), and
  pin the Android NDK version. An unpinned NDK broke another Flutter app's
  reproducible build.
- Commit `pubspec.lock`. F-Droid resolves packages with `flutter pub get
  --enforce-lockfile`.
- Use R8 minification in release builds. It strips the Play Core classes
  Flutter's embedding references, which F-Droid's scanner rejects.
- Avoid packages that ship prebuilt native binaries. A reviewer may ask for
  them to be built from source.
- Never link to a paid store version from inside the app. F-Droid flags that
  as an anti-feature. Using the same package id on Play and F-Droid is fine.
- **Decided: the app is entirely open source under GPL-3.0** (`../LICENSE`).
  Every bundled asset and every dependency must be licensed compatibly
  (OFL fonts are fine; check the GIFs).

**Pricing. Decided:** a small charge on the Apple App Store and Google Play,
to cover the hassle of those stores. Free on F-Droid, as a DMG, as Linux
packages and from source. What this means for the code:
- No paywall, licence check or feature difference between paid and free
  builds. The price pays for the store's convenience, not for features.
- No in-app links or nudges towards the paid versions (the F-Droid rule
  above).
- GPL on Apple's App Store works because the owner holds the copyright.
  Outside contributions would need terms that allow it. Settle that in a
  `CONTRIBUTING.md` before accepting any.

## 8. Not carried over

The implementing agent should **not** bring these in. They solve problems
this app doesn't have:
- music anything: OMR, Verovio, SVG engraving, audio, AirPlay, recordings,
  the tuner, soundfonts
- build flavors, the pub workspace of libraries, vendored packages
- the dev-library sync, the restricted-content checkout, and the repo's
  method-name and copyright rules (keep only the asset catalog, §3.5)
- the violin app's store *scripts* (listing push, screenshot framing, upload
  tooling). Read its `docs/google-play.md` and `docs/fdroid.md` when a store
  submission actually starts, not before.
- iOS Share Extension and App Group work (plain "Open in" is enough)
- the timing and profiling skill (bring it back only if something is slow)

## 9. Open questions for the owner

Answered on 2026-12-18:
- Linux read-aloud is parked.
- Phones are the hard screen size.
- Grown-up mode is findable, with an undoable change log. A PIN may come
  later.
- Distribution channels as in §7.
- Android, Windows and iPhone are in.
- Open source under GPL-3.0. A small price on the Apple and Play stores,
  free everywhere else (§7).

Still open:
1. **Phone orientation:** ship portrait, landscape or both (the layout
   itself is designed: `DESIGN.md` §3a).
2. **PIN for grown-up mode:** whether to have one, and how resets work.
   Later.
3. **Package and bundle id**, and the app's public name on the stores.
4. **Contributor terms** that allow App Store distribution, before accepting outside contributions.
5. **Linux package formats; how Windows ships;** confirm the App Store for
   iPad and iPhone.
6. **How the web build reaches people.**
7. **Starter prompts:** should the authoring export offer them?
8. ~~Reusable skill~~ Done: https://github.com/jameshowison/flutter-agent-dev-loop
   is installed as a copy in `.claude/skills/` (see §6).
