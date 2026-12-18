/// The five levels (DESIGN.md §4). Every level applies to every template.
library;

import 'model.dart';

class LevelSpec {
  const LevelSpec({
    required this.number,
    required this.name,
    required this.blurb,
    required this.coloredCards,
    required this.namedSlots,
    required this.boldTips,
    required this.laterInPile,
    required this.distractors,
  });

  final int number;
  final String name;

  /// One line for the home screen's level card.
  final String blurb;

  /// Level 1: cards wear their type's color. Otherwise white, turning the
  /// slot's color once placed.
  final bool coloredCards;

  /// Slots and strip pills show the type name and job line (Levels 1–3).
  final bool namedSlots;

  /// Level 3: transition words on cards are bold (never a new color).
  final bool boldTips;

  /// How many sentences from later paragraphs sit in the pile too (Level 4+).
  final int laterInPile;

  /// Level 5: sentences borrowed from another essay on the same template,
  /// per paragraph, plus a "Doesn't belong" bin.
  final int distractors;

  static const all = [
    LevelSpec(
      number: 1,
      name: 'Color match',
      blurb: 'Match each colored sentence to its color.',
      coloredCards: true,
      namedSlots: true,
      boldTips: false,
      laterInPile: 0,
      distractors: 0,
    ),
    LevelSpec(
      number: 2,
      name: 'Name the sentence',
      blurb: 'The sentences are white. What job does each one do?',
      coloredCards: false,
      namedSlots: true,
      boldTips: false,
      laterInPile: 0,
      distractors: 0,
    ),
    LevelSpec(
      number: 3,
      name: 'Body paragraphs',
      blurb: 'Put the body paragraphs in order. Watch for transition words.',
      coloredCards: false,
      namedSlots: true,
      boldTips: true,
      laterInPile: 0,
      distractors: 0,
    ),
    LevelSpec(
      number: 4,
      name: 'Whole essay',
      blurb: 'Rebuild the whole essay, one paragraph at a time.',
      coloredCards: false,
      namedSlots: false,
      boldTips: false,
      laterInPile: 1,
      distractors: 0,
    ),
    LevelSpec(
      number: 5,
      name: 'Mix-up',
      blurb: 'Two essays got mixed. Keep only the sentences that belong.',
      coloredCards: false,
      namedSlots: false,
      boldTips: false,
      laterInPile: 1,
      distractors: 2,
    ),
  ];

  static LevelSpec of(int number) => all[number - 1];

  /// The paragraphs this level plays, by index into the template.
  /// Levels 1–2: the first paragraph. Level 3: every body paragraph, one
  /// at a time (owner, 2026-12-18). Levels 4–5: the whole essay.
  List<int> scope(EssayTemplate t) {
    switch (number) {
      case 1 || 2:
        return [0];
      case 3:
        final bodies = [
          for (var i = 0; i < t.paragraphs.length; i++)
            if (t.paragraphs[i].family == Family.body) i,
        ];
        return bodies.isEmpty ? [0] : bodies;
      default:
        return [for (var i = 0; i < t.paragraphs.length; i++) i];
    }
  }

  /// The coach line at the top of the paper.
  String coachLine(Essay essay) => switch (number) {
    1 => 'Drag each sentence to the box with the same color.',
    2 => 'The sentences lost their colors. What job does each one do?',
    3 => 'Transition words are clues. Watch the bold words.',
    4 => 'The boxes lost their names. Follow the colors and arrows.',
    _ =>
      'Two essays got mixed. Only sentences from “${essay.title}” '
          'go on the page.',
  };
}

/// Stars for one essay × level, from the number of wrong drops.
/// Thresholds are not decided yet (DESIGN.md §10); this is the one place
/// they live.
int starsFor(int wrongDrops) => switch (wrongDrops) {
  0 => 3,
  <= 2 => 2,
  _ => 1,
};
