/// One round of play: an essay at a level. Builds the cards, holds what has
/// been placed, and judges each drop (DESIGN.md §4–5).
///
/// Immutable: every move returns a new [GameState], so the UI layer can hold
/// it in one provider above all the play widgets.
library;

import 'dart:math';

import 'levels.dart';
import 'model.dart';

/// A sentence card in play.
class PlayCard {
  const PlayCard({
    required this.id,
    required this.paragraph,
    required this.slot,
    required this.typeId,
    required this.sentence,
    this.fromEssay,
  });

  final String id;

  /// Template paragraph index this card belongs to (for a distractor: the
  /// paragraph whose pile it shows up in).
  final int paragraph;

  /// Slot index within that paragraph in the source essay.
  final int slot;
  final String typeId;
  final Sentence sentence;

  /// Set for a Level 6 distractor: the title of the essay it came from.
  final String? fromEssay;

  bool get isDistractor => fromEssay != null;
}

/// Stable 32-bit FNV-1a, so a round's shuffle is the same on every platform.
int stableHash(String s) {
  var h = 0x811c9dc5;
  for (final c in s.codeUnits) {
    h ^= c;
    h = (h * 0x01000193) & 0xFFFFFFFF;
  }
  return h;
}

/// The fixed set-up of a round: which paragraphs, which cards, in what
/// pile order.
class Round {
  Round._(this.template, this.essay, this.level, this.scope, this.cards);

  /// Builds a round. [distractorSource] is another essay on the same
  /// template, needed for Level 6 only.
  factory Round.build({
    required EssayTemplate template,
    required Essay essay,
    required LevelSpec level,
    Essay? distractorSource,
  }) {
    final scope = level.scope(template);
    final cards = <PlayCard>[];
    for (final p in scope) {
      final spec = template.paragraphs[p];
      for (var s = 0; s < spec.slots.length; s++) {
        cards.add(
          PlayCard(
            id: 'p${p}s$s',
            paragraph: p,
            slot: s,
            typeId: spec.slots[s],
            sentence: essay.paragraphs[p][s],
          ),
        );
      }
    }
    final rng = Random(stableHash('${essay.id}/${level.number}'));
    if (level.distractors > 0 && distractorSource != null) {
      for (final p in scope) {
        final spec = template.paragraphs[p];
        final picks = [for (var s = 0; s < spec.slots.length; s++) s]
          ..shuffle(rng);
        for (final s in picks.take(level.distractors)) {
          cards.add(
            PlayCard(
              id: 'x${p}s$s',
              paragraph: p,
              slot: s,
              typeId: spec.slots[s],
              sentence: distractorSource.paragraphs[p][s],
              fromEssay: distractorSource.title,
            ),
          );
        }
      }
    }
    final answerOrder = [for (final c in cards) c.id];
    cards.shuffle(rng);
    // A pile that happens to be in answer order teaches nothing: rotate it.
    if (cards.length > 1 &&
        [for (final c in cards) c.id].join() == answerOrder.join()) {
      cards.add(cards.removeAt(0));
    }
    return Round._(template, essay, level, scope, List.unmodifiable(cards));
  }

  final EssayTemplate template;
  final Essay essay;
  final LevelSpec level;
  final List<int> scope;

  /// Every card of the round, already in pile order.
  final List<PlayCard> cards;

  PlayCard card(String id) => cards.firstWhere((c) => c.id == id);

  int get totalSlots =>
      scope.fold(0, (n, p) => n + template.paragraphs[p].slots.length);

  GameState start() => GameState._(
    round: this,
    current: scope.first,
    placed: {for (final p in scope) p: const []},
    binned: const {},
    matched: const {},
    wrongDrops: 0,
  );

  /// For a body paragraph in a level with reasons: which of the thesis's
  /// reasons it backs up (body paragraph k, reason k). Else null.
  int? reasonFor(int p) {
    if (!level.reasons || essay.reasons.isEmpty) return null;
    if (template.paragraphs[p].family != Family.body) return null;
    final k = [
      for (var i = 0; i < p; i++)
        if (template.paragraphs[i].family == Family.body) i,
    ].length;
    return k < essay.reasons.length ? k : null;
  }

  /// Whether finishing paragraph [p] starts the reason-marking step: it
  /// holds the thesis, and the level plays reasons.
  bool marksReasonsAfter(int p) =>
      level.reasons &&
      essay.reasons.isNotEmpty &&
      template.thesisSpot?.paragraph == p;
}

/// What happened when a card was dropped.
class DropResult {
  const DropResult._(this.state, {required this.ok, this.hint});

  final GameState state;
  final bool ok;

  /// For a wrong drop: the hint bubble's text.
  final String? hint;

  bool get paragraphDone => ok && state.isParagraphDone(state.current);
  bool get levelDone => ok && state.isLevelDone;
}

class GameState {
  const GameState._({
    required this.round,
    required this.current,
    required this.placed,
    required this.binned,
    required this.matched,
    required this.wrongDrops,
  });

  final Round round;

  /// The paragraph on the paper.
  final int current;

  /// Paragraph index -> (slot, card id) for each sentence placed, in the
  /// order they were placed.
  final Map<int, List<(int, String)>> placed;

  /// Distractors dropped in the "Doesn't belong" bin.
  final Set<String> binned;

  /// Body paragraphs whose reason creature is in the well.
  final Set<int> matched;
  final int wrongDrops;

  /// Paragraph [p] still needs its reason's creature (all its sentences
  /// may be placed already).
  bool needsReason(int p) => round.reasonFor(p) != null && !matched.contains(p);

  EssayTemplate get template => round.template;
  ParagraphSpec get currentSpec => template.paragraphs[current];

  int get placedCount => placed.values.fold(0, (n, l) => n + l.length);

  /// Index of the next empty slot in [p], or null when it is full.
  /// Slots fill in the paragraph's fill order (usually left to right).
  int? nextSlot(int p) {
    final filled = filledSlots(p);
    for (final s in template.paragraphs[p].order) {
      if (!filled.contains(s)) return s;
    }
    return null;
  }

  /// The box that glows and takes drops: none in a body paragraph until its
  /// reason's creature is in the well. Matching first tells the child which
  /// topic sentence to look for (owner, 2026-12-18). None on Level 1,
  /// where every empty box takes drops ([LevelSpec.anyBox]).
  int? glowSlot(int p) =>
      needsReason(p) || round.level.anyBox ? null : nextSlot(p);

  /// Level 1: the box [cardId] goes in, which fills with its color while
  /// it is carried: its own, while empty. Null for a card from elsewhere.
  int? targetSlot(String cardId) {
    final card = round.card(cardId);
    if (card.isDistractor || card.paragraph != current) return null;
    return filledSlots(current).contains(card.slot) ? null : card.slot;
  }

  /// The slots of [p] that hold a sentence.
  Set<int> filledSlots(int p) => {
    for (final (s, _) in placed[p] ?? const <(int, String)>[]) s,
  };

  /// [p]'s placed sentences as (slot, card), in essay (slot) order.
  List<(int, PlayCard)> placedBySlot(int p) =>
      [for (final (s, id) in placed[p]!) (s, round.card(id))]
        ..sort((a, b) => a.$1.compareTo(b.$1));

  bool _isPlaced(String id) =>
      placed.values.any((l) => l.any((e) => e.$2 == id));

  /// Cards not yet placed or binned, in pile order.
  Iterable<PlayCard> get remaining =>
      round.cards.where((c) => !_isPlaced(c.id) && !binned.contains(c.id));

  bool isParagraphDone(int p) =>
      nextSlot(p) == null &&
      !needsReason(p) &&
      !remaining.any((c) => c.isDistractor && c.paragraph == p);

  bool get isLevelDone => round.scope.every(isParagraphDone);

  /// What the pile shows now: the current paragraph's sentences and
  /// distractors, plus a few from later paragraphs (Level 5+).
  List<PlayCard> get pile {
    final mine = [
      for (final c in remaining)
        if (c.paragraph == current) c,
    ];
    final later = [
      for (final c in remaining)
        if (!c.isDistractor && c.paragraph > current) c,
    ].take(round.level.laterInPile);
    final shown = {...mine, ...later};
    return [
      for (final c in round.cards)
        if (shown.contains(c)) c,
    ];
  }

  /// Once [current] is done: the later paragraphs' sentences that sat in
  /// its pile and were rightly left out (Level 5+). Worth a cheer.
  List<PlayCard> get leftOut => [
    for (final c in pile)
      if (!c.isDistractor && c.paragraph > current) c,
  ];

  /// The paragraph to move to after [current] is done, if any is left.
  int? get nextUnfinished {
    for (final p in round.scope) {
      if (p > current && !isParagraphDone(p)) return p;
    }
    for (final p in round.scope) {
      if (!isParagraphDone(p)) return p;
    }
    return null;
  }

  GameState jumpTo(int p) => round.scope.contains(p) ? _copy(current: p) : this;

  /// Hint for the glowing slot (the Hint button).
  String? get nextSlotHint {
    if (needsReason(current)) return reasonHint;
    final s = nextSlot(current);
    if (s == null) return null;
    final t = template.type(currentSpec.slots[s]);
    return 'Next is the ${t.name}: ${t.job}.';
  }

  static const reasonHint =
      'First: which reason from the thesis does this paragraph back up? '
      'Body paragraphs go in the thesis’s order. Drag that reason’s creature '
      'into the circle.';

  /// Drop reason [k]'s creature in the current paragraph's well.
  DropResult matchReason(int k) {
    final want = round.reasonFor(current);
    if (want == null || matched.contains(current)) {
      return DropResult._(this, ok: false);
    }
    if (k != want) {
      final other = [
        for (var p = 0; p < template.paragraphs.length; p++)
          if (round.reasonFor(p) == k) template.paragraphs[p].name,
      ];
      return DropResult._(
        _copy(wrongDrops: wrongDrops + 1),
        ok: false,
        hint: other.isEmpty
            ? 'Not this one. Read the thesis again.'
            : 'That reason goes with ${other.first}. Body paragraphs back up '
                  'the reasons in the thesis’s order.',
      );
    }
    return DropResult._(_copy(matched: {...matched, current}), ok: true);
  }

  /// Drop [cardId] on the current paragraph's glowing slot, or, on Level 1,
  /// on empty box [slot]. There any box but the card's [targetSlot] just
  /// sends it back: no hint, not a mistake (owner, 2026-12-18).
  DropResult dropOnSlot(String cardId, {int? slot}) {
    final card = round.card(cardId);
    if (needsReason(current)) {
      // Not a mistake: the creature comes first.
      return DropResult._(this, ok: false, hint: reasonHint);
    }
    if (round.level.anyBox) {
      return slot != null && slot == targetSlot(cardId)
          ? _place(slot, cardId)
          : DropResult._(this, ok: false);
    }
    final s = nextSlot(current);
    if (s == null) return DropResult._(this, ok: false);
    final spec = currentSpec;
    final slotType = spec.slots[s];
    String? wrong;
    if (card.isDistractor) {
      wrong = round.level.distractors > 0
          ? 'This sentence is from “${card.fromEssay}”. '
                'Drag it to Doesn’t belong.'
          : 'This sentence doesn’t belong here.';
    } else if (card.typeId != slotType) {
      wrong = _typeHint(card);
    } else if (card.paragraph != current) {
      wrong =
          'Right kind of sentence, but it belongs in '
          '${template.paragraphs[card.paragraph].name}.';
    } else if (spec.orderMatters && card.slot != s) {
      wrong = spec.orderReason ?? 'This one goes in a later box.';
    }
    if (wrong != null) {
      return DropResult._(
        _copy(wrongDrops: wrongDrops + 1),
        ok: false,
        hint: wrong,
      );
    }
    return _place(s, cardId);
  }

  DropResult _place(int slot, String cardId) {
    final next = <int, List<(int, String)>>{
      ...placed,
      current: List.unmodifiable([...placed[current]!, (slot, cardId)]),
    };
    return DropResult._(_copy(placed: next), ok: true);
  }

  /// Drop [cardId] in the Level 6 "Doesn’t belong" bin.
  DropResult dropOnBin(String cardId) {
    final card = round.card(cardId);
    if (!card.isDistractor) {
      return DropResult._(
        _copy(wrongDrops: wrongDrops + 1),
        ok: false,
        hint:
            'This one belongs in “${round.essay.title}”. '
            '${_typeHint(card, lead: 'It’s')}',
      );
    }
    return DropResult._(_copy(binned: {...binned, cardId}), ok: true);
  }

  String _typeHint(PlayCard card, {String lead = 'Almost! This one is'}) {
    final custom = card.sentence.hint;
    if (custom != null && custom.isNotEmpty) return custom;
    final t = template.type(card.typeId);
    return '$lead a ${t.name}: ${t.job}.';
  }

  /// This state with [n] wrong drops: undo goes back a placement but keeps
  /// the mistakes made since, so it can't win back stars.
  GameState withWrongDrops(int n) => _copy(wrongDrops: n);

  GameState _copy({
    int? current,
    Map<int, List<(int, String)>>? placed,
    Set<String>? binned,
    Set<int>? matched,
    int? wrongDrops,
  }) => GameState._(
    round: round,
    current: current ?? this.current,
    placed: placed ?? this.placed,
    binned: binned ?? this.binned,
    matched: matched ?? this.matched,
    wrongDrops: wrongDrops ?? this.wrongDrops,
  );
}
