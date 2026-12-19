import 'package:flutter/material.dart';

import '../../core/game.dart';
import '../theme/app_theme.dart';
import '../widgets/dashed_box.dart';
import 'running_paragraph.dart';

/// The paper: the current paragraph's placed sentences running together,
/// then the empty slots as uniform dashed rectangles. The next one glows
/// and is the only drop target (DESIGN.md §3), except on Level 1: grey
/// boxes, all taking drops, and the carried card's own box fills with its
/// color.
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
    this.carrying,
    this.slotSize = const Size(230, 64),
    this.named = true,
    this.only,
  });

  /// The card being dragged, if any. On Level 1 its box fills with color.
  final String? carrying;

  /// Just these empty slots (one run of a paragraph filled out of order);
  /// every empty one when null.
  final Set<int>? only;

  final GameState game;

  /// A card dropped on box [slot].
  final void Function(String cardId, int slot) onDrop;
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
    final anyBox = game.round.level.anyBox;
    final lit = anyBox && carrying != null ? game.targetSlot(carrying!) : null;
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
            onDrop: (id) => onDrop(id, s),
            grey: anyBox,
            lit: s == lit,
            accepts: anyBox ? (id) => game.targetSlot(id) == s : null,
          ),
        ],
      ],
    );
  }
}

/// How long a Level 1 box stays grey once its sentence is picked up, so
/// the child looks over the boxes, and reads them, before the color shows
/// (owner, 2026-12-18).
const kBoxFillDelay = Duration(milliseconds: 2500);

/// How long a Level 1 box then takes to fill with its color.
const kBoxFill = Duration(seconds: 2);

class _Slot extends StatefulWidget {
  const _Slot({
    super.key,
    required this.number,
    required this.shade,
    required this.name,
    required this.job,
    required this.isNext,
    required this.size,
    required this.onDrop,
    this.grey = false,
    this.lit = false,
    this.accepts,
  });

  final int number;
  final TypeShade shade;
  final String? name;
  final String? job;
  final bool isNext;
  final Size size;
  final ValueChanged<String> onDrop;

  /// Level 1: grey until [lit].
  final bool grey;

  /// Level 1: the carried card goes here. After [kBoxFillDelay] the box
  /// fills with its color over [kBoxFill], and glows.
  final bool lit;

  /// Level 1: every box is a drop target, and this says which cards belong
  /// in it (the rest go back to the pile). Null: only the next box takes
  /// drops.
  final bool Function(String cardId)? accepts;

  @override
  State<_Slot> createState() => _SlotState();
}

class _SlotState extends State<_Slot> with SingleTickerProviderStateMixin {
  late final _fill = AnimationController(
    vsync: this,
    duration: kBoxFillDelay + kBoxFill,
    value: widget.grey ? 0 : 1,
  );

  /// The fill's progress: 0 through the delay, then up to 1.
  static final _afterDelay = Interval(
    kBoxFillDelay.inMicroseconds / (kBoxFillDelay + kBoxFill).inMicroseconds,
    1,
  );

  @override
  void didUpdateWidget(_Slot old) {
    super.didUpdateWidget(old);
    if (!widget.grey) {
      _fill.value = 1;
    } else if (widget.lit && !old.lit) {
      _fill.forward(from: 0);
    } else if (!widget.lit) {
      _fill.value = 0;
    }
  }

  @override
  void dispose() {
    _fill.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _fill,
    builder: (context, _) {
      final t = _afterDelay.transform(_fill.value);
      return _build(t, switch (t) {
        >= 1 => widget.shade,
        <= 0 => TypeShade.hidden,
        _ => TypeShade.lerp(TypeShade.hidden, widget.shade, t),
      });
    },
  );

  /// [t]: how far a Level 1 box has filled with its color.
  Widget _build(double t, TypeShade shade) {
    final w = widget;
    // A lit box glows only once its color starts, so the glow doesn't give
    // it away during the delay.
    final glows = w.isNext || (w.lit && t > 0);
    Widget box(bool hovering) => AnimatedScale(
      scale: hovering ? 1.05 : 1,
      duration: const Duration(milliseconds: 120),
      child: SizedBox.fromSize(
        size: w.size,
        child: DashedBox(
          color: shade.dark,
          fill: shade.pale,
          glow: glows ? shade.glow : null,
          strokeWidth: glows ? 3 : 2.5,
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
                child: Text(
                  '${w.number}',
                  style: heading(15, color: shade.onFill),
                ),
              ),
              const SizedBox(width: 10),
              if (w.name != null)
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: w.name, style: heading(17, weight: 600)),
                        TextSpan(
                          text: ' — ${w.job}',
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
    final accepts = w.accepts;
    if (accepts != null) {
      // Takes every card, so a drop on the wrong box is logged, but grows
      // only under its own; the game sends the others back.
      return DragTarget<String>(
        onWillAcceptWithDetails: (_) => true,
        onAcceptWithDetails: (d) => w.onDrop(d.data),
        builder: (context, candidates, _) =>
            box(candidates.any((id) => id != null && accepts(id))),
      );
    }
    if (!w.isNext) return box(false);
    return _KeepInView(
      child: DragTarget<String>(
        onWillAcceptWithDetails: (_) => true,
        onAcceptWithDetails: (d) => w.onDrop(d.data),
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
