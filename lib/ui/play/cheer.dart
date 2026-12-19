import 'package:flutter/material.dart';

import '../../core/game.dart';
import '../celebrate/axolotl_sprite.dart';
import '../theme/app_theme.dart';
import '../theme/axolotl_colors.dart';
import 'running_paragraph.dart';
import 'reasons.dart';
import 'spotlight.dart';

/// The quick cheer after a paragraph (DESIGN.md §5): the dancing axolotl,
/// "Body 1 done!", the paragraph's star sentence and why it matters, any
/// later sentence rightly left in the pile, and an "On to …" button.
class QuickCheer extends StatelessWidget {
  const QuickCheer({
    super.key,
    required this.game,
    required this.paragraph,
    required this.morph,
    required this.onContinue,
    this.creatures = const [],
  });

  final GameState game;
  final int paragraph;

  /// The child's creatures for the thesis's reasons, once chosen.
  final List<String> creatures;
  final AxolotlMorph morph;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final t = game.template;
    final colors = TypeColors.of(t);
    final spec = t.paragraphs[paragraph];
    final shades = [for (final s in spec.slots) colors[s].fill];
    final next = game.nextUnfinished;
    final leftOut = game.leftOut;
    return ColoredBox(
      color: Neutral.scrim,
      child: Center(
        child: Container(
          key: const ValueKey('quick_cheer'),
          width: 520,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Neutral.sheet,
            borderRadius: BorderRadius.circular(24),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AxolotlSprite(
                  morph: morph,
                  pose: AxolotlPose.dancing,
                  accents: shades,
                  width: 180,
                ),
                const SizedBox(height: 8),
                Text('${spec.name} done!', style: heading(30)),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final c in shades)
                      Container(
                        width: 44,
                        height: 12,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: c,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                  ],
                ),
                if (Spotlight.has(t, paragraph)) ...[
                  const SizedBox(height: 16),
                  Spotlight(
                    template: t,
                    essay: game.round.essay,
                    paragraph: paragraph,
                    sentence: thesisWithCreatures(game, paragraph, creatures),
                  ),
                ],
                for (final c in leftOut) ...[
                  const SizedBox(height: 14),
                  _LeftOut(game: game, card: c),
                ],
                const SizedBox(height: 22),
                FilledButton(
                  key: const ValueKey('cheer_continue'),
                  onPressed: onContinue,
                  child: Text(
                    next == null
                        ? 'See your work'
                        : 'On to ${t.paragraphs[next].name}',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "You didn't fall for it!": a later paragraph's sentence that sat in this
/// paragraph's pile and was rightly left out (owner, 2026-12-18, memo 31).
class _LeftOut extends StatelessWidget {
  const _LeftOut({required this.game, required this.card});

  final GameState game;
  final PlayCard card;

  @override
  Widget build(BuildContext context) {
    final t = game.template;
    final type = t.type(card.typeId);
    return Column(
      key: ValueKey('left_out_${card.id}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('You didn’t fall for it!', style: heading(17, weight: 600)),
        RunningParagraph(
          sentences: [(card.typeId, card.sentence)],
          colors: TypeColors.of(t),
          fontSize: 17,
          indent: false,
        ),
        Text(
          'That one is ${t.paragraphs[card.paragraph].name}’s '
          '${type.name.toLowerCase()}. It waits for later.',
          style: const TextStyle(fontSize: 16, color: Neutral.body),
        ),
      ],
    );
  }
}
