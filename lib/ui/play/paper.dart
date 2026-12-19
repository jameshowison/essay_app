import 'package:flutter/material.dart';

import '../../core/game.dart';
import '../theme/app_theme.dart';
import '../widgets/dashed_box.dart';
import 'running_paragraph.dart';

/// The paper: the current paragraph's placed sentences running together,
/// then the empty slots as uniform dashed rectangles. The next one glows
/// and is the only drop target (DESIGN.md §3).
class PaperText extends StatelessWidget {
  const PaperText({
    super.key,
    required this.game,
    this.fontSize = 24,
    this.only,
    this.indent = true,
  });

  final GameState game;
  final double fontSize;

  /// Just these slots' sentences (one run of a paragraph filled out of
  /// order); all placed ones when null.
  final Set<int>? only;
  final bool indent;

  @override
  Widget build(BuildContext context) {
    final p = game.current;
    final spec = game.currentSpec;
    return RunningParagraph(
      textKey: ValueKey(
        only == null ? 'paper_text' : 'paper_text_${only!.first}',
      ),
      colors: TypeColors.of(game.template),
      fontSize: fontSize,
      indent: indent,
      sentences: [
        for (final (s, card) in game.placedBySlot(p))
          if (only == null || only!.contains(s)) (spec.slots[s], card.sentence),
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
    this.named = true,
    this.only,
  });

  /// Just these empty slots (one run of a paragraph filled out of order);
  /// every empty one when null.
  final Set<int>? only;

  final GameState game;
  final ValueChanged<String> onDrop;
  final Size slotSize;

  /// Each box shows its type's name and job, in every level, to re-teach
  /// the types (owner, 2026-12-18). A phone layout may turn this off.
  final bool named;

  @override
  Widget build(BuildContext context) {
    final t = game.template;
    final colors = TypeColors.of(t);
    final spec = game.currentSpec;
    final next = game.nextSlot(game.current);
    if (next == null) return const SizedBox.shrink();
    // Every empty box, in essay order; the next one to fill glows. That's
    // not always the leftmost (the conclusion fills its closing first).
    final filled = game.filledSlots(game.current);
    final empty = [
      for (var s = 0; s < spec.slots.length; s++)
        if (!filled.contains(s) && (only == null || only!.contains(s))) s,
    ];
    if (empty.isEmpty) return const SizedBox.shrink();
    String name(int s) {
      final n = spec.orderNumber(s);
      final base = t.type(spec.slots[s]).name;
      return n == null ? base : '$base $n';
    }

    return Wrap(
      spacing: 16,
      runSpacing: 16,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final s in empty) ...[
          // Ordered repeats ("Background 1", then "Background 2") get an
          // arrow between their boxes (owner, 2026-12-18).
          if (empty.contains(s - 1) && spec.followsInOrder(s))
            Row(
              key: ValueKey('then_$s'),
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('then', style: heading(15, weight: 500)),
                const Icon(Icons.arrow_forward_rounded, color: Neutral.ink),
              ],
            ),
          _Slot(
            key: ValueKey('slot_$s'),
            number: s + 1,
            shade: colors[spec.slots[s]],
            name: named ? name(s) : null,
            job: named ? t.type(spec.slots[s]).job : null,
            isNext: s == game.glowSlot(game.current),
            size: slotSize,
            onDrop: onDrop,
          ),
        ],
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
    return _KeepInView(
      child: DragTarget<String>(
        onWillAcceptWithDetails: (_) => true,
        onAcceptWithDetails: (d) => onDrop(d.data),
        builder: (context, candidates, _) => box(candidates.isNotEmpty),
      ),
    );
  }
}

/// Scrolls the paper so the glowing box is on screen when it becomes the
/// next one. Placed sentences and the thesis strip push it down, and a
/// child can't drag to a box below the fold.
class _KeepInView extends StatefulWidget {
  const _KeepInView({required this.child});

  final Widget child;

  @override
  State<_KeepInView> createState() => _KeepInViewState();
}

class _KeepInViewState extends State<_KeepInView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || Scrollable.maybeOf(context) == null) return;
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
