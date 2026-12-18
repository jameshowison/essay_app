import 'package:flutter/material.dart';

import '../../core/game.dart';
import '../theme/app_theme.dart';
import '../widgets/dashed_box.dart';
import 'running_paragraph.dart';

/// The paper: the current paragraph's placed sentences running together,
/// then the empty slots as uniform dashed rectangles. The next one glows
/// and is the only drop target (DESIGN.md §3).
class PaperText extends StatelessWidget {
  const PaperText({super.key, required this.game, this.fontSize = 24});

  final GameState game;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final p = game.current;
    final spec = game.currentSpec;
    return RunningParagraph(
      textKey: const ValueKey('paper_text'),
      colors: TypeColors.of(game.template),
      fontSize: fontSize,
      sentences: [
        for (final (s, id) in game.placed[p]!.indexed)
          (spec.slots[s], game.round.card(id).sentence),
      ],
    );
  }
}

class EmptySlots extends StatelessWidget {
  const EmptySlots({
    super.key,
    required this.game,
    required this.onDrop,
    this.slotSize = const Size(230, 64),
  });

  final GameState game;
  final ValueChanged<String> onDrop;
  final Size slotSize;

  @override
  Widget build(BuildContext context) {
    final t = game.template;
    final colors = TypeColors.of(t);
    final spec = game.currentSpec;
    final next = game.nextSlot(game.current);
    if (next == null) return const SizedBox.shrink();
    final named = game.round.level.namedSlots;
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        for (var s = next; s < spec.slots.length; s++)
          _Slot(
            key: ValueKey('slot_$s'),
            number: s + 1,
            shade: colors[spec.slots[s]],
            name: named ? t.type(spec.slots[s]).name : null,
            job: named ? t.type(spec.slots[s]).job : null,
            isNext: s == next,
            size: slotSize,
            onDrop: onDrop,
          ),
      ],
    );
  }
}

class _Slot extends StatelessWidget {
  const _Slot({
    super.key,
    required this.number,
    required this.shade,
    required this.name,
    required this.job,
    required this.isNext,
    required this.size,
    required this.onDrop,
  });

  final int number;
  final TypeShade shade;
  final String? name;
  final String? job;
  final bool isNext;
  final Size size;
  final ValueChanged<String> onDrop;

  @override
  Widget build(BuildContext context) {
    Widget box(bool hovering) => AnimatedScale(
      scale: hovering ? 1.05 : 1,
      duration: const Duration(milliseconds: 120),
      child: SizedBox.fromSize(
        size: size,
        child: DashedBox(
          color: shade.dark,
          fill: shade.pale,
          glow: isNext ? shade.glow : null,
          strokeWidth: isNext ? 3 : 2.5,
          dashed: true,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: shade.fill,
                  shape: BoxShape.circle,
                ),
                child: Text('$number', style: heading(15, color: shade.onFill)),
              ),
              const SizedBox(width: 10),
              if (name != null)
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: name, style: heading(17, weight: 600)),
                        TextSpan(
                          text: ' — $job',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Neutral.body,
                          ),
                        ),
                      ],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (!isNext) return box(false);
    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (d) => onDrop(d.data),
      builder: (context, candidates, _) => box(candidates.isNotEmpty),
    );
  }
}
