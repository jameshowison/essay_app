# CLAUDE.md

Environment facts and agent traps only. The design is `docs/DESIGN.md`, the
technology plan `docs/TECH_GUIDE.md`, open work `PLAN.md`.

## Running the app (flutter-agent-dev-loop)

Load the `flutter-agent-dev-loop` skill before running, reloading or verifying
the app. This section holds this project's facts. Where it and the skill
disagree, this section wins.

- **Never** launch with a bare `flutter run`, or with a device-orchestrator
  plugin or tool: they don't know the fifo pattern. Use
  `bash scripts/dev_run.sh <device>`, which prints the pipe, the log and the
  expected build stamp.
- Before every reload: `bash scripts/gen_build_info.sh`, then `echo r > <pipe>`,
  then read the stamp back from the app (`Text` with key `build_stamp`). It
  shows top-left on the profile picker, and in the top bar on the home and
  play screens (level done is part of the play screen).
- Stop only your own run: `bash scripts/dev_stop.sh --fifo <pipe>` (or
  `echo q > <pipe>`). Never `pkill` flutter, dart or sleep.

### Targets (by name, never by UDID/serial)

| Name | What | Use it for |
|---|---|---|
| `macos` | desktop window, opens at 1194×834 (iPad 11″ landscape, set in `macos/Runner/MainFlutterWindow.swift`) | fastest inner loop, tablet layout |
| `macos` + `DEV_VIEWPORT=667x375` | desktop at iPhone SE landscape | phone layout (not built yet) |
| `dev-ipad` | iOS Simulator, iPad | tablet layout, touch |
| `dev-iphone-se` | iOS Simulator, iPhone SE | smallest phone |
| `Hazel iPad` | physical iPad Air (5th gen), USB | real-device check: `bash scripts/ipad_test_install.sh "Hazel iPad"` (release, installs over the top; builds in a mirror under `~/Library/Caches/essay_app-device-build`, so a `dev-ipad` run keeps going) |
| `chrome` / `web-server` | web | web checks; build with `flutter build web --base-href /<subpath>/` |

- App id: Android `name.howison.essay_app`; iOS/macOS bundle id
  `name.howison.essayApp` (iOS ids can't contain `_`). A placeholder until
  the store id is decided (TECH_GUIDE.md §9.3).
- Flavors: none. Entry point: `lib/main.dart`.
- Deployment targets: macOS 12.0, iOS 15.0 (Xcode 27's minimums). Both
  Podfiles force them on every pod in `post_install`.

### Seeing the app

- Marionette: `marionette_flutter` 1.0.0 (pinned exactly) in pubspec.
  `marionette_mcp` 1.0.0 is registered as MCP server `marionette` (absolute
  path `~/.pub-cache/bin/marionette_mcp`; `~/.pub-cache/bin` isn't on PATH).
  The `marionette` CLI (`marionette_cli` 1.0.0) is at
  `~/.pub-cache/bin/marionette`. Read the upstream skill from the pinned
  package first (skill: references/marionette.md).
  - Connect: `grep "VM Service" flutter_run_<device>.log | tail -1`. The URI
    changes on every cold launch. CLI: `marionette register essay <ws uri>`,
    then `marionette -i essay …`.
  - Drag and drop: `marionette -i essay swipe --start-x … --end-x …` from
    a card's centre to the glowing slot's centre works as a real drag.
  - Keys: `card_p<paragraph>s<slot>` (a Level 6 distractor is `card_x…`),
    `slot_<n>` (every empty box shows; only the glowing one accepts
    drops, and the conclusion glows `slot_2` first), `bin`, `progress`,
    `paper_title`, `thesis_strip`, `hint_text`, `quick_cheer`,
    `cheer_continue`, `spotlight_<p>`, `left_out_<card>`,
    `finished_paper`, `level_done_title`, `play_again`, `next_level`,
    `play_level_<n>`, `essay_<id>`, `profile_<id>`, `add_profile`, `back`,
    `undo`, `reasons_step`, `word_<i>`, `creature_<i>`, `reasons_show`,
    `reasons_done`, `reason_well`, `then_<slot>`, `recall_<type>`.
  - Creatures in the thesis strip (`creature_token_<k>`) sit in a text
    span, so Marionette doesn't list them: take their position from a
    screenshot (image px ÷ the screenshot's scale). A highlighter mark is a
    swipe across `word_<i>` centres.
  - Logs: read `flutter_run_<device>.log` (no LogCollector configured).
  - Debug extensions (`lib/debug/`, MCP only; the CLI can't call them):
    `resetUi`, `seedState` (fixtures `empty`, `two_kids`, `list`),
    `describeLayout`.
- Ground truth for progress: one JSON file per key under
  `~/Library/Containers/name.howison.essayApp/Data/Library/Application Support/name.howison.essayApp/store/`
  (`profiles.json`, `progress.<profileId>.json`). On iOS it is
  `Library/Application Support/store/` in the app's data container (no
  bundle-id folder); `xcrun devicectl device info files --domain-type
  appDataContainer --domain-identifier name.howison.essayApp` lists it.

### Tester feedback

- On in debug, and in tester installs (`bash scripts/ipad_test_install.sh
  "Hazel iPad"`, which passes `--dart-define=FEEDBACK=true`). Hold two
  fingers still for 0.7 s anywhere, or right-click on desktop. The note
  takes typing or the keyboard's dictation mic.
- Each note is a store key `feedback.<yyyyMMdd-HHmmss>`: text, screen
  (route name), last action and recent activity (`lib/feedback/activity_log.dart`),
  build, screen size, and a base64 PNG screenshot.
- Pull: `bash scripts/pull_feedback.sh "Hazel iPad"` (the iPad must be
  unlocked; CoreDevice error 4016 means locked) or `… macos`. Notes land in
  `feedback_inbox/<device>/` (gitignored) with `notes.md`.
- Voice memos: `swiftc -parse-as-library -O tool/transcribe.swift -o
  /tmp/transcribe && /tmp/transcribe <files…>` transcribes on-device
  (SpeechTranscriber). SFSpeechRecognizer fails here: Siri and Dictation
  are off.

### Art

- Axolotl sprites are drawn by `lib/ui/celebrate/axolotl_sprite.dart` from
  `docs/design/axolotl-sprites/SPEC.md`. Preview every morph × pose with
  `FLUTTER_TARGET=dev/sprite_sheet.dart bash scripts/dev_run.sh macos`.
- Logo and launcher icons: `flutter test tool/render_logo_test.dart`, then
  `dart run flutter_launcher_icons`. Then `git checkout
  ios/Runner.xcodeproj/project.pbxproj`, because the tool (0.14.4) writes
  `AppIcon` into a yes/no build setting there.

### Tests

- `bash scripts/test_all.sh` runs everything. It must pass before every commit.
- Guard tests: `test/no_network_test.dart`; `test/guards_test.dart` (color
  literals only in `lib/ui/theme/` and `lib/core/palette.dart`, `lib/core`
  is pure Dart, no platform checks outside `lib/ui/adaptive/`, and every
  asset is in `assets/catalog.json`); `test/content_test.dart` (bundled
  essays validate); `test/golden_digest_test.dart` (refresh with
  `UPDATE_SNAPSHOT=1` only for a deliberate change).
- Widget tests: don't `pumpAndSettle` once a cheer is on screen, because its
  animation loops. Use `settle()` in `test/play_screen_test.dart`.

### Traps found here

- 2026-12-18: on macOS, a dev window behind other windows stops drawing
  frames. Marionette then lists 0 elements, and taps seem to do nothing.
  Run `osascript -e 'tell application "essay_app" to activate'`, then
  look again. Drags that land then use out-of-date bounds and count as
  wrong drops, so ignore the stars from such a run. **Don't activate in a
  loop while the owner is at the machine**: it steals their focus. Do long
  UI runs when they're away, or ask first.
- 2026-12-18: buttons below the fold of a scroll view can't be tapped by
  Marionette's key tap. Keep primary actions in a fixed bar (as for level
  done). The next drop box scrolls itself into view for the same reason.
- 2026-12-18: a `MaterialPageRoute` builder runs again on later rebuilds
  (hot reload, for one). Never read `ref` inside it. Build the page first.

### Repo posture

- `dart format`-clean; `test_all.sh` checks it. Platform code goes behind
  façades (`*_io.dart` / `*_web.dart`, see `lib/services/store.dart`). UI
  differences between platforms go in `lib/ui/adaptive/`.
- Bundled content: `assets/content/` (see its README). New asset files also
  need an `assets/catalog.json` entry.
