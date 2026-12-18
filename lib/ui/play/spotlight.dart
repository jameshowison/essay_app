import 'package:flutter/material.dart';

import '../../core/game.dart';
import '../../core/model.dart';
import '../theme/app_theme.dart';
import 'running_paragraph.dart';

/// A paragraph's star sentence, highlighted, with why it matters: taught
/// at the moment of success (owner, 2026-12-18, memo 26).
class Spotlight extends StatelessWidget {
  const Spotlight({
    super.key,
    required this.template,
    required this.essay,
    required this.paragraph,
    this.fontSize = 18,
  });

  final EssayTemplate template;
  final Essay essay;
  final int paragraph;
  final double fontSize;

  /// Whether [paragraph] has a spotlight to show.
  static bool has(EssayTemplate t, int paragraph) =>
      t.paragraphs[paragraph].spotlightSlot != null;

  @override
  Widget build(BuildContext context) {
    final spec = template.paragraphs[paragraph];
    final slot = spec.spotlightSlot;
    if (slot == null) return const SizedBox.shrink();
    final typeId = spec.slots[slot];
    final sentence = essay.paragraphs[paragraph][slot];
    return Column(
      key: ValueKey('spotlight_$paragraph'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const Icon(Icons.star_rounded, size: 22, color: Neutral.ink),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                'Star sentence: ${template.type(typeId).name}',
                style: heading(17, weight: 600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        RunningParagraph(
          sentences: [(typeId, sentence)],
          colors: TypeColors.of(template),
          fontSize: fontSize,
          indent: false,
        ),
        Text(
          spec.spotlightWhy ?? '',
          key: const ValueKey('spotlight_why'),
          style: TextStyle(
            fontSize: fontSize - 1,
            height: 1.35,
            color: Neutral.body,
          ),
        ),
      ],
    );
  }
}

/// The thesis, pinned above the body paragraphs and the conclusion, so a
/// child can tie each one back to it (owner, 2026-12-18, memo 28).
class ThesisStrip extends StatelessWidget {
  const ThesisStrip({super.key, required this.game});

  final GameState game;

  /// Shown when the thesis exists and isn't in the paragraph being played.
  static bool showsFor(GameState g) {
    final spot = g.template.thesisSpot;
    return spot != null && g.current != spot.paragraph;
  }

  @override
  Widget build(BuildContext context) {
    final t = game.template;
    final spot = t.thesisSpot;
    if (spot == null) return const SizedBox.shrink();
    final typeId = t.paragraphs[spot.paragraph].slots[spot.slot];
    final sentence = game.round.essay.paragraphs[spot.paragraph][spot.slot];
    return Container(
      key: const ValueKey('thesis_strip'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
      decoration: BoxDecoration(
        color: Neutral.paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Neutral.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            game.currentSpec.family == Family.conclusion
                ? 'The ${t.type(typeId).name.toLowerCase()} your conclusion '
                      'echoes'
                : 'The ${t.type(typeId).name.toLowerCase()} this paragraph '
                      'backs up',
            style: const TextStyle(fontSize: 13, color: Neutral.muted),
          ),
          RunningParagraph(
            sentences: [(typeId, sentence)],
            colors: TypeColors.of(t),
            fontSize: 17,
            indent: false,
          ),
        ],
      ),
    );
  }
}
