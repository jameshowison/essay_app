/// Drag and focus state for the play screen, held above the essay map,
/// order strip, paper and pile, so the tablet layout (C) and the phone
/// layout (Phone C) can both place those widgets (TECH_GUIDE.md §2).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/game.dart';
import '../core/levels.dart';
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
  });

  final GameState game;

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
    return PlayState(game: round.start());
  }

  void startDrag(String cardId) => state = state.copyWith(
    draggingCardId: () => cardId,
    focusedCardId: () => cardId,
    hint: () => null,
  );

  void endDrag() => state = state.copyWith(draggingCardId: () => null);

  void focus(String? cardId) =>
      state = state.copyWith(focusedCardId: () => cardId);

  void dropOnSlot(String cardId) {
    final g = state.game;
    final box = (g.nextSlot(g.current) ?? 0) + 1;
    _apply(
      g.dropOnSlot(cardId),
      cardId,
      '${g.template.paragraphs[g.current].name} box $box',
    );
  }

  void dropOnBin(String cardId) =>
      _apply(state.game.dropOnBin(cardId), cardId, 'the bin');

  void _apply(DropResult r, String cardId, String onto) {
    _log(r, cardId, onto);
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
    state = state.copyWith(
      game: r.state,
      hint: () => null,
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
      '${r.ok ? 'right' : 'wrong, hint "${r.hint}"'}'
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
