# Axolotl celebration sprites

12 animated SVG sprites (4 axolotl color morphs × 3 poses) for celebrating students who organize essay sections. Original artwork; free to use and adapt.

- `index.html`: preview of all 12. Open in a browser.
- `svg/`: standalone animated SVGs, named `axolotl-<morph>-<pose>.svg`.
- `SPEC.md`: construction spec for recreating or extending the set.
- `generate.py`: rebuilds every file (`python3 generate.py`).

To get a .gif for slides, open an SVG in a browser and screen-record it.

## In the app

The app doesn't ship these SVG files. They animate with CSS keyframes and
CSS custom properties, which Flutter's SVG renderers don't support. Instead,
`lib/ui/celebrate/axolotl_sprite.dart` draws the sprites from this
`SPEC.md`: the same path strings, coordinates and timings. The SVGs, the
generator and `index.html` stay here as the art reference.

Differences in the app, so color keeps meaning sentence type only
(DESIGN.md §2):
- Props (confetti, bursts, dots) take the colors of the paragraph just
  finished. The background card is neutral paper, and labels are ink.
- Calculating labels are the template's paragraph names, not fixed text.
- The axolotl's own morph colors are unchanged (`lib/ui/theme/axolotl_colors.dart`).
- Each child keeps one morph (picked from the profile id).
- "Reduce motion" holds a still frame.

Where the poses are used: dancing for the quick cheer after a paragraph,
mind blown when Levels 1–3 are done, calculating when Levels 4–5 are done.

**The logo** (`AxolotlLogoPainter`, same file) is a variant of the
leucistic calculating sprite. Three floating pills in the intro, body and
conclusion family colors replace the text labels. After changing it:
`flutter test tool/render_logo_test.dart`, then `dart run flutter_launcher_icons`.
Then revert the `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS`
change the tool makes in `ios/Runner.xcodeproj/project.pbxproj`.

**Making more:** follow `SPEC.md`, "Extending the set". A morph is one more
`AxolotlMorph`. A pose is one more `AxolotlPose`, with its props and face in
`_AxolotlPainter`. Preview them all with
`FLUTTER_TARGET=dev/sprite_sheet.dart bash scripts/dev_run.sh macos`.
