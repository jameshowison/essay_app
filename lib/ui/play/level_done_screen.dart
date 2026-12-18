import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/game.dart';
import '../../core/levels.dart';
import '../../debug/build_stamp.dart';
import '../../state/play_controller.dart';
import '../../state/providers.dart';
import '../adaptive/read_aloud.dart';
import '../theme/app_theme.dart';
import '../widgets/stars.dart';
import '../celebrate/axolotl_sprite.dart';
import 'play_screen.dart';
import 'running_paragraph.dart';

/// Level done (DESIGN.md §5): a bigger cheer, stars, the finished
/// paragraph(s) in color, Read it to me, and Next level.
class LevelDoneScreen extends ConsumerWidget {
  const LevelDoneScreen({
    super.key,
    required this.roundKey,
    required this.game,
    required this.stars,
  });

  final RoundKey roundKey;
  final GameState game;
  final int stars;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = game.template;
    final colors = TypeColors.of(t);
    final level = game.round.level;
    final paragraphs = [
      for (final p in game.round.scope)
        [
          for (final (s, id) in game.placed[p]!.indexed)
            (t.paragraphs[p].slots[s], game.round.card(id).sentence),
        ],
    ];
    final allFills = {
      for (final p in game.round.scope)
        for (final s in t.paragraphs[p].slots) colors[s].fill,
    }.toList();
    final hasNext = level.number < LevelSpec.all.length;
    final readText = paragraphs
        .map((p) => p.map((e) => e.$2.text).join(' '))
        .join('\n\n');

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Home',
                      iconSize: 28,
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.home_rounded),
                    ),
                    const BuildStamp(),
                  ],
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(40, 0, 40, 40),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 820),
                    child: Column(
                      children: [
                        AxolotlSprite(
                          morph: morphFor(roundKey.profileId),
                          pose: level.number <= 3
                              ? AxolotlPose.mindBlown
                              : AxolotlPose.calculating,
                          accents: allFills,
                          labels: [
                            for (final p in game.round.scope)
                              t.paragraphs[p].name.toLowerCase(),
                          ],
                          width: 300,
                        ),
                        Text(
                          level.number <= 2
                              ? 'You built the ${t.paragraphs[game.round.scope.first].name.toLowerCase()}!'
                              : level.number == 3
                              ? (game.round.scope.length > 1
                                    ? 'You built the body paragraphs!'
                                    : 'You built a body paragraph!')
                              : 'You built the whole essay!',
                          key: const ValueKey('level_done_title'),
                          style: heading(34),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        StarRow(stars: stars, size: 40),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: Neutral.sheet,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: const [
                              BoxShadow(
                                color: Neutral.shadow,
                                blurRadius: 24,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(game.round.essay.title, style: heading(24)),
                              const SizedBox(height: 12),
                              for (final p in paragraphs) ...[
                                RunningParagraph(
                                  sentences: p,
                                  colors: colors,
                                  fontSize: 21,
                                ),
                                const SizedBox(height: 14),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Container(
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
                    onPressed: () => _go(context, roundKey),
                    child: const Text('Play again'),
                  ),
                  if (hasNext)
                    FilledButton(
                      key: const ValueKey('next_level'),
                      onPressed: () => _go(context, (
                        profileId: roundKey.profileId,
                        essayId: roundKey.essayId,
                        level: roundKey.level + 1,
                      )),
                      child: const Text('Next level'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _go(BuildContext context, RoundKey key) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        settings: RouteSettings(
          name: 'play level ${key.level} "${key.essayId}"',
        ),
        builder: (_) => PlayScreen(roundKey: key),
      ),
    );
  }
}
