/// The only place in `lib/ui/` where color literals may appear (enforced by
/// test/color_literals_test.dart). Neutral colors live here; sentence-type
/// colors come from [TypeColors], because color means sentence type and
/// nothing else (DESIGN.md §2). Everything else is ink, paper and greys:
/// emphasis uses weight, outline or glow.
library;

import 'package:flutter/material.dart';

import '../../core/model.dart';
import '../../core/palette.dart';

abstract final class Neutral {
  static const ink = Color(0xFF1F2328);
  static const body = Color(0xFF3B4048);
  static const muted = Color(0xFF565C64);
  static const faint = Color(0xFF8A8F96);
  static const paper = Color(0xFFF6F1E7);
  static const sheet = Color(0xFFFFFDF7);
  static const white = Color(0xFFFFFFFF);
  static const line = Color(0xFFE6DFD0);
  static const cardEdge = Color(0xFFD9D3C7);
  static const buttonEdge = Color(0xFFE0D8C8);
  static const chip = Color(0xFFEFE8DA);
  static const greyed = Color(0xFFC9BFA9);
  static const shadow = Color(0x1F1F2328);
  static const scrim = Color(0x661F2328);
  static const devChrome = Color(0xFF303030);

  /// The highlighter for marking the thesis's reasons. Grey, because color
  /// means sentence type (DESIGN.md §2).
  static const mark = Color(0xFFD9D2C2);
}

const String kHeadingFont = 'Fredoka';
const String kBodyFont = 'Atkinson';

/// Fredoka is a variable font: weight goes through the wght axis.
TextStyle heading(
  double size, {
  double weight = 600,
  Color color = Neutral.ink,
}) => TextStyle(
  fontFamily: kHeadingFont,
  fontSize: size,
  color: color,
  fontVariations: [FontVariation.weight(weight)],
  height: 1.15,
);

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: kBodyFont,
    scaffoldBackgroundColor: Neutral.paper,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Neutral.ink,
      surface: Neutral.sheet,
      onSurface: Neutral.ink,
      primary: Neutral.ink,
      onPrimary: Neutral.white,
    ),
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: Neutral.ink,
      displayColor: Neutral.ink,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Neutral.ink,
        foregroundColor: Neutral.white,
        minimumSize: const Size(44, 48),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        textStyle: heading(18, weight: 500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Neutral.ink,
        minimumSize: const Size(44, 48),
        side: const BorderSide(color: Neutral.buttonEdge, width: 2),
        textStyle: heading(17, weight: 500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );
}

/// One sentence type's color, as Flutter colors.
class TypeShade {
  TypeShade(Shade s)
    : fill = Color(s.fill),
      pale = Color(s.pale),
      dark = Color(s.dark),
      glow = Color(s.glow),
      onFill = Color(s.inkOnFill);

  const TypeShade._raw(this.fill, this.pale, this.dark, this.glow, this.onFill);

  /// A box whose color isn't shown yet (Level 1: it shows once a sentence
  /// is held on it, so the child reads the box first).
  static const hidden = TypeShade._raw(
    Neutral.greyed,
    Neutral.chip,
    Neutral.faint,
    Neutral.mark,
    Neutral.ink,
  );

  static TypeShade lerp(TypeShade a, TypeShade b, double t) => TypeShade._raw(
    Color.lerp(a.fill, b.fill, t)!,
    Color.lerp(a.pale, b.pale, t)!,
    Color.lerp(a.dark, b.dark, t)!,
    Color.lerp(a.glow, b.glow, t)!,
    Color.lerp(a.onFill, b.onFill, t)!,
  );

  final Color fill;
  final Color pale;
  final Color dark;
  final Color glow;
  final Color onFill;

  /// Text on the dark tip shade is always white.
  Color get onDark => Neutral.white;
}

/// Type id -> [TypeShade] for one template.
class TypeColors {
  TypeColors._(this._shades);

  static final _cache = Expando<TypeColors>();

  /// One fill per family (intro, body, conclusion), for marks that stand
  /// for "the parts of an essay", such as the logo.
  static List<Color> ofFamilies() => [
    Color(familyShades[Family.intro]![1].fill),
    Color(familyShades[Family.body]![0].fill),
    Color(familyShades[Family.conclusion]![1].fill),
  ];

  factory TypeColors.of(EssayTemplate t) => _cache[t] ??= TypeColors._({
    for (final e in assignShades(t).entries) e.key: TypeShade(e.value),
  });

  final Map<String, TypeShade> _shades;

  TypeShade operator [](String typeId) => _shades[typeId]!;
}
