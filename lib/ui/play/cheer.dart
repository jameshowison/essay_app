import 'package:flutter/material.dart';

import '../../core/game.dart';
import '../celebrate/axolotl_sprite.dart';
import '../theme/app_theme.dart';
import '../theme/axolotl_colors.dart';

/// The quick cheer after a paragraph (DESIGN.md §5): the dancing axolotl,
/// "Body 1 done!", the paragraph's colors, and an "On to …" button.
class QuickCheer extends StatelessWidget {
  const QuickCheer({
    super.key,
    required this.game,
    required this.paragraph,
    required this.morph,
    required this.onContinue,
  });

  final GameState game;
  final int paragraph;
  final AxolotlMorph morph;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final t = game.template;
    final colors = TypeColors.of(t);
    final spec = t.paragraphs[paragraph];
    final shades = [for (final s in spec.slots) colors[s].fill];
    final next = game.nextUnfinished;
    return ColoredBox(
      color: Neutral.scrim,
      child: Center(
        child: Container(
          key: const ValueKey('quick_cheer'),
          width: 420,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Neutral.sheet,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AxolotlSprite(
                morph: morph,
                pose: AxolotlPose.dancing,
                accents: shades,
                width: 220,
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
    );
  }
}
