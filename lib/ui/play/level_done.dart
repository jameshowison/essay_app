import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/game.dart';
import '../../core/levels.dart';
import '../../state/play_controller.dart';
import '../../state/providers.dart';
import '../adaptive/read_aloud.dart';
import '../celebrate/axolotl_sprite.dart';
import '../theme/app_theme.dart';
import '../widgets/stars.dart';
import 'play_screen.dart';
import 'running_paragraph.dart';
import 'reasons.dart';
import 'spotlight.dart';

/// Level done happens on the play screen, with the finished paper in view,
/// so a grown-up can ask the child to read it back (owner, 2026-12-18,
/// memo 27). These are its three parts: the paper, the cheer panel (in the
/// pile's place) and the action bar.

String levelDoneTitle(GameState game) {
  final t = game.template;
  final scope = game.round.scope;
  return switch (game.round.level.scopeKind) {
    LevelScope.first || LevelScope.conclusion =>
      'You built the ${t.paragraphs[scope.first].name.toLowerCase()}!',
    LevelScope.body =>
      scope.length > 1
          ? 'You built the body paragraphs!'
          : 'You built a body paragraph!',
    LevelScope.all => 'You built the whole essay!',
  };
}

/// The level's paragraphs, as built, under the essay's title.
class FinishedPaper extends StatelessWidget {
  const FinishedPaper({super.key, required this.game});

  final GameState game;

  @override
  Widget build(BuildContext context) {
    final t = game.template;
    final colors = TypeColors.of(t);
    return Column(
      key: const ValueKey('finished_paper'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(game.round.essay.title, style: heading(26)),
        const SizedBox(height: 14),
        for (final p in game.round.scope) ...[
          RunningParagraph(
            sentences: [
              for (final (s, card) in game.placedBySlot(p))
                (t.paragraphs[p].slots[s], card.sentence),
            ],
            colors: colors,
            fontSize: 22,
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

/// The cheer, in the pile's column: the axolotl, the title, the stars and
/// the level's star sentence.
class LevelDonePanel extends StatelessWidget {
  const LevelDonePanel({
    super.key,
    required this.game,
    required this.stars,
    required this.profileId,
    this.creatures = const [],
  });

  final GameState game;
  final int stars;
  final String profileId;

  /// The child's creatures for the thesis's reasons, once chosen.
  final List<String> creatures;

  @override
  Widget build(BuildContext context) {
    final t = game.template;
    final colors = TypeColors.of(t);
    final scope = game.round.scope;
    final whole = game.round.level.scopeKind == LevelScope.all;
    final first = scope.first;
    return SingleChildScrollView(
      key: const ValueKey('level_done_panel'),
      child: Column(
        children: [
          AxolotlSprite(
            morph: morphFor(profileId),
            pose: whole ? AxolotlPose.calculating : AxolotlPose.mindBlown,
            accents: {
              for (final p in scope)
                for (final s in t.paragraphs[p].slots) colors[s].fill,
            }.toList(),
            labels: whole
                ? [for (final p in scope) t.paragraphs[p].name.toLowerCase()]
                : const [],
            width: 280,
          ),
          const SizedBox(height: 6),
          Text(
            levelDoneTitle(game),
            key: const ValueKey('level_done_title'),
            style: heading(28),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          StarRow(stars: stars, size: 36),
          if (Spotlight.has(t, first)) ...[
            const SizedBox(height: 18),
            Spotlight(
              template: t,
              essay: game.round.essay,
              paragraph: first,
              sentence: thesisWithCreatures(game, first, creatures),
            ),
          ],
        ],
      ),
    );
  }
}

/// Read it to me, Play again, Next level: in a fixed bar, never below a
/// scroll view's fold.
class LevelDoneActions extends ConsumerWidget {
  const LevelDoneActions({
    super.key,
    required this.game,
    required this.roundKey,
    required this.onPlayAgain,
  });

  final GameState game;
  final RoundKey roundKey;
  final VoidCallback onPlayAgain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasNext = roundKey.level < LevelSpec.all.length;
    final readText = [
      for (final p in game.round.scope)
        [
          for (final (_, card) in game.placedBySlot(p)) card.sentence.text,
        ].join(' '),
    ].join('\n\n');
    return Container(
      key: const ValueKey('level_done_actions'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        color: Neutral.sheet,
        border: Border(top: BorderSide(color: Neutral.line, width: 2)),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 12,
        alignment: WrapAlignment.center,
        children: [
          if (canReadAloud(context))
            OutlinedButton.icon(
              key: const ValueKey('read_it'),
              onPressed: () => ref.read(speechProvider).speak(readText),
              icon: const Icon(Icons.volume_up_rounded),
              label: const Text('Read it to me'),
            ),
          OutlinedButton(
            key: const ValueKey('play_again'),
            onPressed: onPlayAgain,
            child: const Text('Play again'),
          ),
          if (hasNext)
            FilledButton(
              key: const ValueKey('next_level'),
              onPressed: () {
                final next = (
                  profileId: roundKey.profileId,
                  essayId: roundKey.essayId,
                  level: roundKey.level + 1,
                );
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    settings: RouteSettings(
                      name: 'play level ${next.level} "${next.essayId}"',
                    ),
                    builder: (_) => PlayScreen(roundKey: next),
                  ),
                );
              },
              child: const Text('Next level'),
            ),
        ],
      ),
    );
  }
}
