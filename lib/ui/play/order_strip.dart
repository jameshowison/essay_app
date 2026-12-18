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
    final filled = game.placed[game.current]!.length;
    final named = game.round.level.namedSlots;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 8,
      children: [
        for (final (s, typeId) in spec.slots.indexed) ...[
          if (s > 0)
            const Icon(
              Icons.arrow_forward_rounded,
              size: 20,
              color: Neutral.faint,
            ),
          _pill(
            shade: colors[typeId],
            label: named && (!nameOnlyNext || s == filled)
                ? t.type(typeId).name
                : null,
            placed: s < filled,
            next: s == filled,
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
