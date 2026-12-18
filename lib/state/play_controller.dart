/// Drag and focus state for the play screen, held above the essay map,
/// order strip, paper and pile, so the tablet layout (C) and the phone
/// layout (Phone C) can both place those widgets (TECH_GUIDE.md §2).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/game.dart';
import '../core/levels.dart';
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
    String? bouncedCardId,
    int? bounceCount,
    String? Function()? draggingCardId,
    String? Function()? focusedCardId,
    int? Function()? cheerFor,
    bool? finished,
  }) => PlayState(
    game: game ?? this.game,
    hint: hint != null ? hint() : this.hint,
    bouncedCardId: bouncedCardId ?? this.bouncedCardId,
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

  void dropOnSlot(String cardId) =>
      _apply(state.game.dropOnSlot(cardId), cardId);

  void dropOnBin(String cardId) => _apply(state.game.dropOnBin(cardId), cardId);

  void _apply(DropResult r, String cardId) {
    if (!r.ok) {
      state = state.copyWith(
        game: r.state,
        hint: () => r.hint,
        bouncedCardId: cardId,
        bounceCount: state.bounceCount + 1,
        draggingCardId: () => null,
      );
      return;
    }
    state = state.copyWith(
      game: r.state,
      hint: () => null,
      draggingCardId: () => null,
      focusedCardId: () => null,
      cheerFor: r.paragraphDone ? () => r.state.current : null,
    );
    if (r.levelDone) _recordStars();
  }

  /// "On to …" on the quick cheer: on to the next unfinished paragraph, or
  /// the level-done screen.
  void continueAfterCheer() {
    final g = state.game;
    final next = g.nextUnfinished;
    state = state.copyWith(
      cheerFor: () => null,
      game: next == null ? g : g.jumpTo(next),
      finished: next == null,
    );
  }

  void jumpTo(int paragraph) => state = state.copyWith(
    game: state.game.jumpTo(paragraph),
    hint: () => null,
    focusedCardId: () => null,
  );

  void showHint() =>
      state = state.copyWith(hint: () => state.game.nextSlotHint);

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
