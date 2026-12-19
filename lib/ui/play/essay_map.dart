import 'package:flutter/material.dart';

import '../../core/game.dart';
import '../theme/app_theme.dart';
import '../widgets/dashed_box.dart';
import 'reasons.dart';

/// The essay map: one button per paragraph, each a stack of bars, one per
/// slot (DESIGN.md §3). Finished: solid bars at each sentence's real
/// length, plus a check. Current: dark outline, the next slot's bar glows.
/// Not started: dashed full-width bars. Tapping a paragraph jumps to it.
///
/// [compact] drops the names, for the phone layout (bars only).
class EssayMap extends StatelessWidget {
  const EssayMap({
    super.key,
    required this.game,
    required this.onJump,
    this.compact = false,
    this.creatures = const [],
  });

  final GameState game;
  final ValueChanged<int> onJump;
  final bool compact;

  /// The child's creatures, one per reason: a body paragraph whose reason
  /// is matched shows its creature (owner, 2026-12-18).
  final List<String> creatures;

  String? _creatureFor(int p) {
    final k = game.round.reasonFor(p);
    if (k == null || !game.matched.contains(p) || k >= creatures.length) {
      return null;
    }
    return creatures[k];
  }

  @override
  Widget build(BuildContext context) {
    final t = game.template;
    final colors = TypeColors.of(t);
    final essay = game.round.essay;
    final longest = [
      for (final p in essay.paragraphs) ...[for (final s in p) s.text.length],
    ].fold(1, (a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!compact)
          Padding(
            padding: const EdgeInsets.only(bottom: 10, left: 4),
            child: Text('Your essay', style: heading(16, color: Neutral.muted)),
          ),
        for (final (p, spec) in t.paragraphs.indexed) ...[
          _ParagraphButton(
            key: ValueKey('map_${spec.id}'),
            name: compact ? null : spec.name,
            inScope: game.round.scope.contains(p),
            current: p == game.current,
            done: game.round.scope.contains(p) && game.isParagraphDone(p),
            creature: _creatureFor(p),
            onTap: () => onJump(p),
            bars: [
              for (final (s, typeId) in spec.slots.indexed)
                _bar(
                  shade:
                      game.round.level.holdToReveal &&
                          !game.filledSlots(p).contains(s)
                      ? TypeShade.hidden
                      : colors[typeId],
                  placed:
                      game.round.scope.contains(p) &&
                      game.filledSlots(p).contains(s),
                  next: p == game.current && game.glowSlot(p) == s,
                  length: essay.paragraphs[p][s].text.length / longest,
                ),
            ],
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _bar({
    required TypeShade shade,
    required bool placed,
    required bool next,
    required double length,
  }) {
    const h = 9.0;
    if (placed) {
      return FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: length.clamp(0.3, 1.0),
        child: Container(
          height: h,
          decoration: BoxDecoration(
            color: shade.fill,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      );
    }
    return SizedBox(
      height: h,
      child: DashedBox(
        color: shade.dark,
        fill: shade.pale,
        glow: next ? shade.glow : null,
        radius: 4,
        strokeWidth: 1.5,
      ),
    );
  }
}

class _ParagraphButton extends StatelessWidget {
  const _ParagraphButton({
    super.key,
    required this.name,
    required this.inScope,
    required this.current,
    required this.done,
    required this.onTap,
    required this.bars,
    this.creature,
  });

  final String? name;
  final bool inScope;
  final bool current;
  final bool done;
  final String? creature;
  final VoidCallback onTap;
  final List<Widget> bars;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: inScope ? 1 : 0.45,
      child: Material(
        color: current ? Neutral.white : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: current ? Neutral.ink : Neutral.buttonEdge,
            width: current ? 3 : 2,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: inScope && !current ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (name != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Expanded(child: Text(name!, style: heading(15))),
                        if (creature != null)
                          Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: CreatureBadge(
                              key: const ValueKey('map_creature'),
                              creature: creature!,
                              size: 24,
                            ),
                          ),
                        if (done)
                          const Icon(
                            Icons.check_circle,
                            size: 18,
                            color: Neutral.ink,
                          ),
                      ],
                    ),
                  ),
                for (final b in bars) ...[b, const SizedBox(height: 5)],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
