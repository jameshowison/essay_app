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
    this.sentence,
  });

  /// Drawn in place of the plain sentence: the thesis with the child's
  /// creatures by its reasons.
  final Widget? sentence;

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
        this.sentence ??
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

/// Earlier sentences pinned above this paragraph, from the template's
/// `recall`: the thesis above a body paragraph (owner, memo 28), the hook
/// and thesis above the conclusion (iPad note, 2026-12-18). Shown in essay
/// order, though the conclusion echoes them in reverse.
class RecallStrip extends StatelessWidget {
  const RecallStrip({super.key, required this.game, this.thesisRow});

  final GameState game;

  /// Replaces the plain thesis line (the reasons and their creatures).
  final Widget? thesisRow;

  static bool showsFor(GameState g) => g.currentSpec.recall.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final t = game.template;
    final spec = game.currentSpec;
    final colors = TypeColors.of(t);
    final thesis = t.thesisSpot;
    final rows = <Widget>[];
    for (final typeId in spec.recall) {
      final spot = t.recallSpot(game.current, typeId);
      if (spot == null) continue;
      final sentence = game.round.essay.paragraphs[spot.paragraph][spot.slot];
      final isThesis = thesis != null && spot == thesis;
      rows.add(
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            key: ValueKey('recall_$typeId'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.type(typeId).name,
                style: heading(14, weight: 600, color: Neutral.muted),
              ),
              if (isThesis && thesisRow != null)
                thesisRow!
              else
                RunningParagraph(
                  sentences: [(typeId, sentence)],
                  colors: colors,
                  fontSize: 17,
                  indent: false,
                ),
            ],
          ),
        ),
      );
    }
    if (rows.isEmpty) return const SizedBox.shrink();
    final lead = spec.family == Family.conclusion
        ? 'From your intro. Your conclusion echoes these.'
        : 'From your intro. This paragraph backs up the thesis.';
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
            lead,
            style: const TextStyle(fontSize: 13, color: Neutral.muted),
          ),
          ...rows,
        ],
      ),
    );
  }
}
