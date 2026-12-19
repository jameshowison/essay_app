/// Drag and focus state for the play screen, held above the essay map,
/// order strip, paper and pile, so the tablet layout (C) and the phone
/// layout (Phone C) can both place those widgets (TECH_GUIDE.md §2).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/game.dart';
import '../core/levels.dart';
import '../core/progress.dart';
import '../feedback/activity_log.dart';
import 'providers.dart';

typedef RoundKey = ({String profileId, String essayId, int level});

class PlayState {
  const PlayState({
    required this.game,
    this.hint,
    this.bouncedCardId,
    this.bounceCount = 0,
    this.draggingCardId,
    this.focusedCardId,
    this.cheerFor,
    this.finished = false,
    this.history = const [],
    this.marking = false,
    this.creatures = const [],
  });

  /// The intro (with the thesis) is done: the child marks the thesis's
  /// reasons and picks a creature for each, before the cheer.
  final bool marking;

  /// One creature per reason, in reason order.
  final List<String> creatures;

  final GameState game;

  /// Game states before each right drop or binning, newest last: Undo
  /// (owner's iPad note, 2026-12-18) pops one.
  final List<GameState> history;

  /// Also from level done: undoing there brings the last sentence back to
  /// the pile; stars already recorded stay (owner, 2026-12-18).
  bool get canUndo => history.isNotEmpty;

  /// The hint bubble's text, after a wrong drop or the Hint button.
  final String? hint;

  /// The card that just slid back to the pile, and a counter so the same
  /// card can bounce twice in a row.
  final String? bouncedCardId;
  final int bounceCount;

  final String? draggingCardId;

  /// The card shown in full in the phone's focus pane (unused on tablets).
  final String? focusedCardId;

  /// Paragraph just finished: shows the quick cheer.
  final int? cheerFor;

  /// The whole level is done: show the level-done screen.
  final bool finished;

  PlayState copyWith({
    GameState? game,
    String? Function()? hint,
    String? Function()? bouncedCardId,
    int? bounceCount,
    String? Function()? draggingCardId,
    String? Function()? focusedCardId,
    int? Function()? cheerFor,
    bool? finished,
    List<GameState>? history,
    bool? marking,
    List<String>? creatures,
  }) => PlayState(
    game: game ?? this.game,
    hint: hint != null ? hint() : this.hint,
    bouncedCardId: bouncedCardId != null ? bouncedCardId() : this.bouncedCardId,
    bounceCount: bounceCount ?? this.bounceCount,
    draggingCardId: draggingCardId != null
        ? draggingCardId()
        : this.draggingCardId,
    focusedCardId: focusedCardId != null ? focusedCardId() : this.focusedCardId,
    cheerFor: cheerFor != null ? cheerFor() : this.cheerFor,
    finished: finished ?? this.finished,
    history: history ?? this.history,
    marking: marking ?? this.marking,
    creatures: creatures ?? this.creatures,
  );
}

class PlayController extends Notifier<PlayState> {
  PlayController(this.key);
  final RoundKey key;

  @override
  PlayState build() {
    final lib = ref.read(contentProvider).requireValue;
    final essay = lib.essay(key.essayId);
    final siblings = lib.siblings(essay);
    final round = Round.build(
      template: lib.template(essay.templateId),
      essay: essay,
      level: LevelSpec.of(key.level),
      distractorSource: siblings.isEmpty ? null : siblings.first,
    );
    activityLog.add(
      'started level ${key.level} (${round.level.name}) on "${essay.title}"',
    );
    final progress = ref.read(progressProvider(key.profileId)).value;
    return PlayState(
      game: round.start(),
      creatures:
          progress?.creaturesFor(essay.id, essay.reasons.length) ??
          kCreatures.take(essay.reasons.length).toList(),
    );
  }

  void startDrag(String cardId) => state = state.copyWith(
    draggingCardId: () => cardId,
    focusedCardId: () => cardId,
    hint: () => null,
  );

  void endDrag() => state = state.copyWith(draggingCardId: () => null);

  void focus(String? cardId) =>
      state = state.copyWith(focusedCardId: () => cardId);

  /// [cardId] dropped on box [slot] of the current paragraph (on Level 1
  /// any empty box takes drops; otherwise only the glowing one).
  void dropOnSlot(String cardId, int slot) {
    final g = state.game;
    final box = slot + 1;
    _apply(
      g.dropOnSlot(cardId, slot: slot),
      cardId,
      '${g.template.paragraphs[g.current].name} box $box',
    );
  }

  void dropOnBin(String cardId) =>
      _apply(state.game.dropOnBin(cardId), cardId, 'the bin');

  void _apply(DropResult r, String cardId, String onto) {
    _log(r, cardId, onto);
    if (!r.ok && r.hint == null) {
      // Level 1, another box: the card just goes back, no wiggle, no hint,
      // not a mistake (owner, 2026-12-18).
      state = state.copyWith(draggingCardId: () => null);
      return;
    }
    if (!r.ok) {
      state = state.copyWith(
        game: r.state,
        hint: () => r.hint,
        bouncedCardId: () => cardId,
        bounceCount: state.bounceCount + 1,
        draggingCardId: () => null,
      );
      return;
    }
    _accept(r);
  }

  /// A right drop (a card, a binning or a reason's creature).
  void _accept(DropResult r) {
    final cur = r.state.current;
    state = state.copyWith(
      game: r.state,
      history: [...state.history, state.game],
      hint: () => null,
      marking: r.paragraphDone && r.state.round.marksReasonsAfter(cur),
      bouncedCardId: () => null,
      draggingCardId: () => null,
      focusedCardId: () => null,
      // The last paragraph has no quick cheer: the level-done celebration
      // happens on the paper (owner, 2026-12-18).
      cheerFor: r.paragraphDone && !r.levelDone ? () => r.state.current : null,
      finished: r.levelDone,
    );
    if (r.levelDone) {
      activityLog.add('level done, $stars stars');
      _recordStars();
    }
  }

  /// Drop reason [k]'s creature in the current body paragraph's well.
  void dropCreature(int k) {
    final g = state.game;
    final r = g.matchReason(k);
    activityLog.add(
      'dropped reason ${k + 1}\'s creature on ${g.currentSpec.name}: '
      '${r.ok ? 'right' : 'wrong, hint "${r.hint}"'}',
    );
    if (!r.ok) {
      state = state.copyWith(game: r.state, hint: () => r.hint);
      return;
    }
    _accept(r);
  }

  /// The child marked every reason and chose [chosen] creatures for them.
  void finishMarking(List<String> chosen) {
    activityLog.add('marked the reasons: ${chosen.join(' ')}');
    state = state.copyWith(marking: false, creatures: chosen);
    ref
        .read(progressProvider(key.profileId).notifier)
        .setCreatures(key.essayId, chosen);
  }

  /// Takes back the last right drop or binning: the sentence goes back to
  /// the pile, and the paragraph it was in becomes current again.
  void undo() {
    if (!state.canUndo) return;
    final prev = state.history.last;
    final card = _lastMoved(prev, state.game);
    activityLog.add('tapped Undo${card == null ? '' : ' ($card back)'}');
    state = state.copyWith(
      game: prev.withWrongDrops(state.game.wrongDrops),
      history: state.history.sublist(0, state.history.length - 1),
      cheerFor: () => null,
      hint: () => null,
      bouncedCardId: () => null,
      marking: false,
      finished: false,
    );
  }

  String? _lastMoved(GameState before, GameState after) {
    for (final c in before.remaining) {
      if (!after.remaining.contains(c)) return c.id;
    }
    return null;
  }

  /// Play the same round again from the start.
  void restart() {
    activityLog.add('tapped Play again');
    state = build();
  }

  /// "On to …" on the quick cheer: on to the next unfinished paragraph, or
  /// the level-done celebration.
  void continueAfterCheer() {
    final g = state.game;
    final next = g.nextUnfinished;
    activityLog.add(
      next == null
          ? 'tapped See your work'
          : 'tapped On to ${g.template.paragraphs[next].name}',
    );
    state = state.copyWith(
      cheerFor: () => null,
      game: next == null ? g : g.jumpTo(next),
      finished: next == null,
    );
  }

  void jumpTo(int paragraph) {
    activityLog.add(
      'jumped to ${state.game.template.paragraphs[paragraph].name}',
    );
    state = state.copyWith(
      game: state.game.jumpTo(paragraph),
      hint: () => null,
      focusedCardId: () => null,
    );
  }

  void showHint() {
    activityLog.add('tapped Hint: "${state.game.nextSlotHint}"');
    state = state.copyWith(hint: () => state.game.nextSlotHint);
  }

  /// One line for the activity log, e.g. `dropped p1s2 (Commentary,
  /// "This means…") on Body 1 box 3: wrong, hint "…"`.
  void _log(DropResult r, String cardId, String onto) {
    final g = state.game;
    final card = g.round.card(cardId);
    final type = g.template.types.firstWhere((t) => t.id == card.typeId).name;
    final words = card.sentence.text.split(' ');
    final quote = words.length > 6
        ? '${words.take(6).join(' ')}…'
        : card.sentence.text;
    activityLog.add(
      'dropped $cardId ($type, "$quote") on $onto: '
      '${r.ok
          ? 'right'
          : r.hint == null
          ? 'wrong box, sent back'
          : 'wrong, hint "${r.hint}"'}'
      '${r.paragraphDone ? '; paragraph done' : ''}'
      '${r.levelDone ? '; level done' : ''}',
    );
  }

  void dismissHint() => state = state.copyWith(hint: () => null);

  int get stars => starsFor(state.game.wrongDrops);

  void _recordStars() {
    ref
        .read(progressProvider(key.profileId).notifier)
        .record(key.essayId, key.level, stars);
  }
}

final playProvider = NotifierProvider.autoDispose
    .family<PlayController, PlayState, RoundKey>(PlayController.new);
