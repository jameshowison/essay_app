/// The axolotl color morphs (docs/design/axolotl-sprites/SPEC.md, "Color
/// morph tokens"). These are the creature's own colors. They are a
/// character, not UI emphasis, so they sit outside the sentence-type rule.
/// The sprite's props (confetti, bursts, labels) and background follow the
/// rule: props take the finished paragraph's type colors, and the background
/// is neutral paper.
library;

import 'package:flutter/painting.dart';

class AxolotlMorph {
  const AxolotlMorph({
    required this.id,
    required this.name,
    required this.skin,
    required this.light,
    required this.line,
    required this.gill,
    required this.eye,
    required this.ring,
    required this.mouth,
    required this.cheek,
  });

  final String id;
  final String name;
  final Color skin, light, line, gill, eye, mouth, cheek;

  /// Iris ring; null where the spec says transparent.
  final Color? ring;

  static const all = [
    AxolotlMorph(
      id: 'leucistic',
      name: 'Leucistic',
      skin: Color(0xFFF4C0D1),
      light: Color(0xFFFBEAF0),
      line: Color(0xFFED93B1),
      gill: Color(0xFFD4537E),
      eye: Color(0xFF2C2C2C),
      ring: null,
      mouth: Color(0xFF72243E),
      cheek: Color(0xFFED93B1),
    ),
    AxolotlMorph(
      id: 'wild-type',
      name: 'Wild type',
      skin: Color(0xFF6E7B45),
      light: Color(0xFF97A86A),
      line: Color(0xFF4E5A2E),
      gill: Color(0xFF8A4B5E),
      eye: Color(0xFF1A1A1A),
      ring: Color(0xFFEF9F27),
      mouth: Color(0xFF2E3518),
      cheek: Color(0xFF8C9A5E),
    ),
    AxolotlMorph(
      id: 'golden-albino',
      name: 'Golden albino',
      skin: Color(0xFFFAC775),
      light: Color(0xFFFAEEDA),
      line: Color(0xFFEF9F27),
      gill: Color(0xFFE8836B),
      eye: Color(0xFFD4537E),
      ring: null,
      mouth: Color(0xFF854F0B),
      cheek: Color(0xFFF0997B),
    ),
    AxolotlMorph(
      id: 'melanoid',
      name: 'Melanoid',
      skin: Color(0xFF3A3F4A),
      light: Color(0xFF5E6472),
      line: Color(0xFF2C2C2C),
      gill: Color(0xFF5A4670),
      eye: Color(0xFF111111),
      ring: Color(0xFFB3B3B3),
      mouth: Color(0xFFC9C2D6),
      cheek: Color(0xFF555B68),
    ),
  ];
}

/// Fixed face colors from the spec (mind-blown eyes, eye highlights).
abstract final class AxolotlFace {
  static const eyeWhite = Color(0xFFFFFFFF);
  static const eyeOutline = Color(0xFF2C2C2C);
}
