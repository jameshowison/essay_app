/// Color means sentence type, and nothing else (DESIGN.md §2).
///
/// Each type gets a [Shade]: the next unused one in its family, in the order
/// the template lists its types (DESIGN.md §7). Values are ARGB ints so this
/// file stays pure Dart; `lib/ui/theme/` turns them into Flutter colors.
library;

import 'model.dart';

/// The four tones of one sentence type's color.
class Shade {
  const Shade({
    required this.fill,
    required this.pale,
    required this.dark,
    required this.glow,
    this.inkOnFill = ink,
  });

  /// Placed sentence highlight, colored card, finished bar.
  final int fill;

  /// Empty slot and not-yet pill background.
  final int pale;

  /// Dashed borders and the transition-word tip.
  final int dark;

  /// The glow around the next slot.
  final int glow;

  /// Text color on [fill].
  final int inkOnFill;
}

const int ink = 0xFF1F2328;
const int white = 0xFFFFFFFF;

/// The poster's bold, bright shades, from the storyboard. Warm for intro,
/// cool for body, purple for conclusion. Assignment cycles if a family has
/// more types than shades (the builder could warn about that).
const Map<Family, List<Shade>> familyShades = {
  Family.intro: [
    Shade(
      fill: 0xFFFFD21F,
      pale: 0xFFFFF2C0,
      dark: 0xFFD9A800,
      glow: 0xFFFFE680,
    ),
    Shade(
      fill: 0xFFFF9F2E,
      pale: 0xFFFFE4C4,
      dark: 0xFFD97700,
      glow: 0xFFFFD4A1,
    ),
    Shade(
      fill: 0xFFEE5A36,
      pale: 0xFFFAD1C7,
      dark: 0xFFB8381A,
      glow: 0xFFF6AC9A,
    ),
  ],
  Family.body: [
    Shade(
      fill: 0xFF3B82F6,
      pale: 0xFFC8DCFC,
      dark: 0xFF1D4ED8,
      glow: 0xFFBEDCFE,
    ),
    Shade(
      fill: 0xFF93C5FD,
      pale: 0xFFE1EFFE,
      dark: 0xFF5A9EF0,
      glow: 0xFFCEE5FE,
    ),
    // Was teal (#14B8A6); it read as green, so cyan-blue (owner, 2026-12-18).
    Shade(
      fill: 0xFF0EA5E9,
      pale: 0xFFBAE6FD,
      dark: 0xFF0369A1,
      glow: 0xFF7DD3FC,
    ),
    Shade(
      fill: 0xFF1E3A8A,
      pale: 0xFFC0C8DE,
      dark: 0xFF0F1F57,
      glow: 0xFF9AA6CA,
      inkOnFill: white,
    ),
  ],
  Family.conclusion: [
    Shade(
      fill: 0xFFC4B5FD,
      pale: 0xFFEEEAFE,
      dark: 0xFF9F86F7,
      glow: 0xFFDAC8FA,
    ),
    Shade(
      fill: 0xFF7C3AED,
      pale: 0xFFDAC8FA,
      dark: 0xFF5B21B6,
      glow: 0xFFC4B5FD,
      inkOnFill: white,
    ),
    Shade(
      fill: 0xFFC026D3,
      pale: 0xFFEDC2F3,
      dark: 0xFF8E1A9C,
      glow: 0xFFEDC2F3,
      inkOnFill: white,
    ),
  ],
};

/// Type id -> its shade, assigned in template order within each family.
Map<String, Shade> assignShades(EssayTemplate template) {
  final used = <Family, int>{};
  return {
    for (final t in template.types)
      t.id: () {
        final list = familyShades[t.family]!;
        final i = used.update(t.family, (n) => n + 1, ifAbsent: () => 0);
        return list[i % list.length];
      }(),
  };
}
