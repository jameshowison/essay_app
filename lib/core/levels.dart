/// The six levels (DESIGN.md §4). Every level applies to every template.
library;

import 'model.dart';

/// Which paragraphs a level plays.
enum LevelScope {
  /// The first paragraph (the intro).
  first,

  /// Every body paragraph, one at a time.
  body,

  /// Every conclusion paragraph.
  conclusion,

  /// The whole essay.
  all,
}

class LevelSpec {
  const LevelSpec({
    required this.number,
    required this.name,
    required this.blurb,
    required this.scopeKind,
    required this.coloredCards,
    required this.boldTips,
    required this.laterInPile,
    required this.distractors,
    this.reasons = false,
  });

  final int number;
  final String name;

  /// One line for the home screen's level card.
  final String blurb;

  final LevelScope scopeKind;

  /// Level 1: cards wear their type's color. Otherwise white, turning the
  /// slot's color once placed.
  final bool coloredCards;

  /// Level 1: the boxes are grey, and every empty one takes drops, in any
  /// order. Picking up a card fills its own box with its color, slowly, so
  /// the child reads the box while it fills (owner, 2026-12-18). A drop on
  /// another box just sends the card back.
  bool get anyBox => coloredCards;

  /// Levels 3–4: transition words on cards are bold (never a new color).
  final bool boldTips;

  /// How many sentences from later paragraphs sit in the pile too (Level 5+).
  final int laterInPile;

  /// Level 6: sentences borrowed from another essay on the same template,
  /// per paragraph, plus a "Doesn't belong" bin.
  final int distractors;

  /// The thesis's reasons are in play: marked with creatures at the end of
  /// the intro, matched to each body paragraph (owner, 2026-12-18). Not on
  /// Level 1 (just colors) or Level 4 (no body paragraphs).
  final bool reasons;

  /// Every level names its boxes on the tablet, to re-teach the types
  /// (owner, 2026-12-18), so naming is the layout's choice, not the level's.
  static const all = [
    LevelSpec(
      number: 1,
      name: 'Color match',
      blurb: 'Match each colored sentence to its color.',
      scopeKind: LevelScope.first,
      coloredCards: true,
      boldTips: false,
      laterInPile: 0,
      distractors: 0,
    ),
    LevelSpec(
      number: 2,
      name: 'Name the sentence',
      blurb: 'The sentences are white. What job does each one do?',
      scopeKind: LevelScope.first,
      coloredCards: false,
      boldTips: false,
      laterInPile: 0,
      distractors: 0,
      reasons: true,
    ),
    LevelSpec(
      number: 3,
      name: 'Body paragraphs',
      blurb: 'Put the body paragraphs in order. Watch for transition words.',
      scopeKind: LevelScope.body,
      coloredCards: false,
      boldTips: true,
      laterInPile: 0,
      distractors: 0,
      reasons: true,
    ),
    LevelSpec(
      number: 4,
      name: 'Conclusion',
      blurb: 'Finish strong. Say your big answer again, in new words.',
      scopeKind: LevelScope.conclusion,
      coloredCards: false,
      boldTips: true,
      laterInPile: 0,
      distractors: 0,
    ),
    LevelSpec(
      number: 5,
      name: 'Whole essay',
      blurb: 'Rebuild the whole essay, one paragraph at a time.',
      scopeKind: LevelScope.all,
      coloredCards: false,
      boldTips: false,
      laterInPile: 1,
      distractors: 0,
      reasons: true,
    ),
    LevelSpec(
      number: 6,
      name: 'Mix-up',
      blurb: 'Two essays got mixed. Keep only the sentences that belong.',
      scopeKind: LevelScope.all,
      coloredCards: false,
      boldTips: false,
      laterInPile: 1,
      distractors: 2,
      reasons: true,
    ),
  ];

  static LevelSpec of(int number) => all[number - 1];

  /// The paragraphs this level plays, by index into the template.
  List<int> scope(EssayTemplate t) {
    List<int> family(Family f) {
      final found = [
        for (var i = 0; i < t.paragraphs.length; i++)
          if (t.paragraphs[i].family == f) i,
      ];
      return found.isEmpty ? [0] : found;
    }

    return switch (scopeKind) {
      LevelScope.first => [0],
      LevelScope.body => family(Family.body),
      LevelScope.conclusion => family(Family.conclusion),
      LevelScope.all => [for (var i = 0; i < t.paragraphs.length; i++) i],
    };
  }

  /// The coach line at the top of the paper.
  String coachLine(Essay essay) => switch (number) {
    1 =>
      'Pick up a sentence. Its box lights up in its color. Read the box, '
          'then drop it there.',
    2 => 'The sentences lost their colors. What job does each one do?',
    3 => 'Transition words are clues. Watch the bold words.',
    4 => 'Your conclusion echoes your thesis. Watch the bold words.',
    5 => 'One sentence in the pile belongs to a later paragraph. Leave it.',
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
