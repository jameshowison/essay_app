import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/game.dart';
import '../../debug/build_stamp.dart';
import '../../state/play_controller.dart';
import '../../state/providers.dart';
import '../adaptive/read_aloud.dart';
import '../celebrate/axolotl_sprite.dart';
import '../theme/app_theme.dart';
import 'cheer.dart';
import 'essay_map.dart';
import 'level_done.dart';
import 'order_strip.dart';
import 'paper.dart';
import 'pile.dart';
import 'reasons.dart';
import 'spotlight.dart';

/// The play screen. Drag and focus state live in [playProvider], above the
/// essay map, order strip, paper and pile, so a layout only arranges them.
/// Today there is one layout, tablet layout C (DESIGN.md §3); Phone C
/// (§3a) will be a second arrangement of the same widgets, chosen here by
/// size.
class PlayScreen extends ConsumerWidget {
  const PlayScreen({super.key, required this.roundKey});

  final RoundKey roundKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = playProvider(roundKey);
    final play = ref.watch(provider);
    final ctl = ref.read(provider.notifier);

    final game = play.game;
    // The reason-marking step comes first, over whatever follows the intro
    // (the quick cheer, or level done on Name the sentence).
    final marking = play.marking
        ? Positioned.fill(
            child: ReasonsStep(
              game: game,
              initial: play.creatures,
              onDone: ctl.finishMarking,
            ),
          )
        : null;
    if (play.finished) {
      return Scaffold(
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  _TopBar(play: play, onHint: null, onUndo: ctl.undo),
                  Expanded(
                    child: _FinishedLayout(
                      play: play,
                      ctl: ctl,
                      profileId: roundKey.profileId,
                    ),
                  ),
                  LevelDoneActions(
                    game: game,
                    roundKey: roundKey,
                    onPlayAgain: ctl.restart,
                  ),
                ],
              ),
              ?marking,
            ],
          ),
        ),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _TopBar(play: play, onHint: ctl.showHint, onUndo: ctl.undo),
                Expanded(
                  child: _TabletLayout(play: play, ctl: ctl),
                ),
              ],
            ),
            if (play.hint != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 24,
                child: Center(
                  child: HintBubble(text: play.hint!, onClose: ctl.dismissHint),
                ),
              ),
            if (marking != null)
              marking
            else if (play.cheerFor != null)
              Positioned.fill(
                child: QuickCheer(
                  game: game,
                  paragraph: play.cheerFor!,
                  morph: morphFor(roundKey.profileId),
                  onContinue: ctl.continueAfterCheer,
                  // Shown once chosen: hidden behind the marking step.
                  creatures: play.marking ? const [] : play.creatures,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Layout C: essay map on the left, paper in the middle (order strip on
/// top), pile on the right.
class _TabletLayout extends StatelessWidget {
  const _TabletLayout({required this.play, required this.ctl});

  final PlayState play;
  final PlayController ctl;

  @override
  Widget build(BuildContext context) {
    final game = play.game;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 150,
            child: SingleChildScrollView(
              child: EssayMap(
                game: game,
                onJump: ctl.jumpTo,
                creatures: play.creatures,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _Sheet(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(32, 24, 32, 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      game.currentSpec.name,
                      key: const ValueKey('paper_title'),
                      style: heading(26),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.lightbulb_outline,
                          size: 20,
                          color: Neutral.body,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            game
                                    .template
                                    .paragraphs[game.current]
                                    .fillOrderHint ??
                                game.round.level.coachLine(game.round.essay),
                            style: const TextStyle(
                              fontSize: 17,
                              color: Neutral.body,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (RecallStrip.showsFor(game)) ...[
                      const SizedBox(height: 12),
                      RecallStrip(
                        game: game,
                        thesisRow: _reasonsInPlay(game)
                            ? ThesisWithReasons(
                                game: game,
                                creatures: play.creatures,
                                draggable:
                                    game.round.reasonFor(game.current) !=
                                        null &&
                                    !game.matched.contains(game.current),
                              )
                            : null,
                      ),
                    ],
                    const SizedBox(height: 16),
                    OrderStrip(game: game),
                    const SizedBox(height: 22),
                    _Paper(play: play, ctl: ctl),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 300,
            child: Pile(
              play: play,
              cardWidth: 288,
              onDragStart: ctl.startDrag,
              onDragEnd: ctl.endDrag,
              onDropInBin: ctl.dropOnBin,
            ),
          ),
        ],
      ),
    );
  }
}

bool _reasonsInPlay(GameState g) =>
    g.round.level.reasons && g.round.essay.reasons.isNotEmpty;

/// The paper: placed sentences run together, and the empty boxes follow.
/// A paragraph filled out of order (the conclusion) alternates runs of
/// text and runs of boxes, so it always reads in essay order.
class _Paper extends StatelessWidget {
  const _Paper({required this.play, required this.ctl});

  final PlayState play;
  final PlayController ctl;

  @override
  Widget build(BuildContext context) {
    final game = play.game;
    final n = game.currentSpec.slots.length;
    final filled = game.filledSlots(game.current);
    final tooQuick = game.round.level.holdToReveal ? ctl.tooQuick : null;
    final runs = <(bool, Set<int>)>[];
    for (var s = 0; s < n; s++) {
      final f = filled.contains(s);
      if (runs.isEmpty || runs.last.$1 != f) runs.add((f, {}));
      runs.last.$2.add(s);
    }
    if (runs.length <= 2 && (runs.first.$1 || filled.isEmpty)) {
      // In order: the text (with its reason well), then the boxes.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PaperWithWell(play: play, ctl: ctl),
          const SizedBox(height: 22),
          EmptySlots(game: game, onDrop: ctl.dropOnSlot, onTooQuick: tooQuick),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, (isText, slots)) in runs.indexed) ...[
          if (i > 0) const SizedBox(height: 18),
          isText
              ? PaperText(game: game, only: slots, indent: slots.contains(0))
              : EmptySlots(
                  game: game,
                  onDrop: ctl.dropOnSlot,
                  onTooQuick: tooQuick,
                  only: slots,
                ),
        ],
      ],
    );
  }
}

/// The paper's text. In a body paragraph with a reason to match, the well
/// comes first, with a prompt; once the topic sentence is placed it sits
/// in the first line's indent.
class _PaperWithWell extends StatelessWidget {
  const _PaperWithWell({required this.play, required this.ctl});

  final PlayState play;
  final PlayController ctl;

  @override
  Widget build(BuildContext context) {
    final game = play.game;
    final k = game.round.reasonFor(game.current);
    if (k == null) return PaperText(game: game);
    final well = ReasonWell(
      creature: game.matched.contains(game.current) ? play.creatures[k] : null,
      onDrop: ctl.dropCreature,
    );
    if (game.placed[game.current]!.isEmpty) {
      // The well comes first, where the topic sentence will start.
      return Row(
        children: [
          well,
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              game.matched.contains(game.current)
                  ? 'Now find the topic sentence about that reason.'
                  : 'Which reason does ${game.currentSpec.name} back up? '
                        'Drag its creature from the thesis into the circle.',
              key: const ValueKey('reason_prompt'),
              style: heading(18, weight: 500),
            ),
          ),
        ],
      );
    }
    const fontSize = 24.0;
    return Stack(
      children: [
        PaperText(game: game, fontSize: fontSize),
        Positioned(left: 0, top: (fontSize * 1.9 - 40) / 2, child: well),
      ],
    );
  }
}

/// Level done: the essay map, the finished paper, and the cheer where the
/// pile was.
class _FinishedLayout extends StatelessWidget {
  const _FinishedLayout({
    required this.play,
    required this.ctl,
    required this.profileId,
  });

  final PlayState play;
  final PlayController ctl;
  final String profileId;

  @override
  Widget build(BuildContext context) {
    final game = play.game;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 150,
            child: SingleChildScrollView(
              child: EssayMap(
                game: game,
                onJump: (_) {},
                creatures: play.creatures,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _Sheet(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(32, 24, 32, 32),
                child: FinishedPaper(game: game),
              ),
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 300,
            child: LevelDonePanel(
              game: game,
              stars: ctl.stars,
              profileId: profileId,
              creatures: play.marking ? const [] : play.creatures,
            ),
          ),
        ],
      ),
    );
  }
}

/// The paper's sheet: white, rounded, softly lifted.
class _Sheet extends StatelessWidget {
  const _Sheet({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Neutral.sheet,
      borderRadius: BorderRadius.circular(18),
      boxShadow: const [
        BoxShadow(color: Neutral.line, offset: Offset(0, 1)),
        BoxShadow(color: Neutral.shadow, blurRadius: 24, offset: Offset(0, 8)),
      ],
    ),
    child: child,
  );
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.play,
    required this.onHint,
    required this.onUndo,
  });

  final PlayState play;

  /// Null once the level is done: no Hint or Undo button.
  final VoidCallback? onHint;
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final game = play.game;
    final level = game.round.level;
    final total = game.round.totalSlots;
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: const BoxDecoration(
        color: Neutral.sheet,
        border: Border(bottom: BorderSide(color: Neutral.line, width: 2)),
      ),
      child: Row(
        children: [
          IconButton(
            key: const ValueKey('back'),
            tooltip: 'Back',
            iconSize: 28,
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(width: 4),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Level ${level.number}',
                style: const TextStyle(fontSize: 13, color: Neutral.muted),
              ),
              Text(level.name, style: heading(20)),
            ],
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Neutral.chip,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                game.round.essay.title,
                style: const TextStyle(fontSize: 15),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Flexible(child: BuildStamp()),
          const Spacer(),
          Text(
            '${game.placedCount} of $total',
            key: const ValueKey('progress'),
            style: heading(16, weight: 500, color: Neutral.muted),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 120,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : game.placedCount / total,
                minHeight: 10,
                color: Neutral.ink,
                backgroundColor: Neutral.line,
              ),
            ),
          ),
          if (onUndo != null) ...[
            const SizedBox(width: 16),
            OutlinedButton.icon(
              key: const ValueKey('undo'),
              onPressed: play.canUndo ? onUndo : null,
              icon: const Icon(Icons.undo_rounded),
              label: const Text('Undo'),
            ),
          ],
          if (onHint != null) ...[
            const SizedBox(width: 8),
            OutlinedButton.icon(
              key: const ValueKey('hint'),
              onPressed: onHint,
              icon: const Icon(Icons.lightbulb_outline),
              label: const Text('Hint'),
            ),
          ],
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}

/// The gentle hint after a wrong drop: no red X, just the sentence's job
/// (DESIGN.md §5). It can be read aloud.
class HintBubble extends ConsumerWidget {
  const HintBubble({super.key, required this.text, required this.onClose});

  final String text;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Material(
      key: const ValueKey('hint_bubble'),
      color: Neutral.white,
      elevation: 6,
      shadowColor: Neutral.shadow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Neutral.ink, width: 2),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 8, 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lightbulb, color: Neutral.ink),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  text,
                  key: const ValueKey('hint_text'),
                  style: const TextStyle(fontSize: 18, height: 1.3),
                ),
              ),
              if (canReadAloud(context))
                IconButton(
                  tooltip: 'Read the hint to me',
                  onPressed: () => ref.read(speechProvider).speak(text),
                  icon: const Icon(Icons.volume_up_rounded),
                ),
              IconButton(
                key: const ValueKey('hint_close'),
                tooltip: 'Close',
                onPressed: onClose,
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
