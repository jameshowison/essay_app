import 'package:flutter/material.dart';

import '../../core/game.dart';
import '../theme/app_theme.dart';
import '../widgets/dashed_box.dart';

/// The order strip: pills joined by arrows, `Topic → Detail → …`
/// (DESIGN.md §3). Placed = solid color; next = pale with glow; later =
/// pale dashed. Levels 4–5 leave the pills blank.
///
/// [nameOnlyNext] is the phone variant: only the next pill shows its name.
class OrderStrip extends StatelessWidget {
  const OrderStrip({super.key, required this.game, this.nameOnlyNext = false});

  final GameState game;
  final bool nameOnlyNext;

  @override
  Widget build(BuildContext context) {
    final t = game.template;
    final colors = TypeColors.of(t);
    final spec = game.currentSpec;
    final filled = game.filledSlots(game.current);
    final next = game.glowSlot(game.current);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 8,
      children: [
        for (final (s, typeId) in spec.slots.indexed) ...[
          if (s > 0)
            // An ordered repeat's arrow is dark: this order matters.
            Icon(
              Icons.arrow_forward_rounded,
              size: spec.followsInOrder(s) ? 24 : 20,
              color: spec.followsInOrder(s) ? Neutral.ink : Neutral.faint,
            ),
          _pill(
            shade: game.round.level.holdToReveal && !filled.contains(s)
                ? TypeShade.hidden
                : colors[typeId],
            // Named in every level, to re-teach the types (owner, 2026-12-18).
            label: !nameOnlyNext || s == next
                ? [
                    t.type(typeId).name,
                    if (spec.orderNumber(s) case final n?) '$n',
                  ].join(' ')
                : null,
            placed: filled.contains(s),
            next: s == next,
          ),
        ],
      ],
    );
  }

  Widget _pill({
    required TypeShade shade,
    required String? label,
    required bool placed,
    required bool next,
  }) {
    final text = Text(
      label ?? '',
      style: heading(
        16,
        weight: 500,
        color: placed ? shade.onFill : Neutral.ink,
      ),
    );
    const pad = EdgeInsets.symmetric(horizontal: 14, vertical: 6);
    final child = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: label == null ? 64 : 0,
        minHeight: 32,
      ),
      child: Padding(padding: pad, child: text),
    );
    if (placed) {
      return Container(
        decoration: BoxDecoration(
          color: shade.fill,
          borderRadius: BorderRadius.circular(18),
        ),
        child: child,
      );
    }
    return DashedBox(
      color: shade.dark,
      fill: shade.pale,
      glow: next ? shade.glow : null,
      dashed: !next,
      radius: 18,
      strokeWidth: next ? 3 : 2,
      child: child,
    );
  }
}
