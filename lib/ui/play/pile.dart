import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/game.dart';
import '../../state/play_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/dashed_box.dart';

/// The pile: sentence cards, slightly rotated; the dragged card lifts
/// (DESIGN.md §3). Level 1 cards wear their color; the rest are white,
/// with transition words bold on Level 3. Level 5 adds the bin.
class Pile extends StatefulWidget {
  const Pile({
    super.key,
    required this.play,
    required this.onDragStart,
    required this.onDragEnd,
    required this.onDropInBin,
    this.cardWidth = 300,
  });

  final PlayState play;
  final ValueChanged<String> onDragStart;
  final VoidCallback onDragEnd;
  final ValueChanged<String> onDropInBin;
  final double cardWidth;

  @override
  State<Pile> createState() => _PileState();
}

class _PileState extends State<Pile> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final play = widget.play;
    final game = play.game;
    final cards = game.pile;
    final cardWidth = widget.cardWidth;
    final onDragStart = widget.onDragStart;
    final onDragEnd = widget.onDragEnd;
    final onDropInBin = widget.onDropInBin;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10, left: 4),
          child: Text('The pile', style: heading(16, color: Neutral.muted)),
        ),
        // An always-visible bar shows there is more below (iPad note,
        // 2026-12-18). Cards only lift on a sideways drag, so an up-down
        // swipe on a card scrolls the pile.
        Expanded(
          child: Scrollbar(
            controller: _scroll,
            thumbVisibility: true,
            thickness: 8,
            radius: const Radius.circular(4),
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(6, 4, 14, 12),
              children: [
                for (final (i, c) in cards.indexed)
                  // Keyed here, on the list's own child, so a card keeps its
                  // element (and doesn't replay its wiggle) when one above it
                  // leaves the pile.
                  Padding(
                    key: ValueKey('pile_${c.id}'),
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _DraggableCard(
                      key: ValueKey('card_${c.id}'),
                      card: c,
                      game: game,
                      tilt: (i.isEven ? 1 : -1) * 1.2 * pi / 180,
                      width: cardWidth,
                      bounce: play.bouncedCardId == c.id ? play.bounceCount : 0,
                      onDragStart: () => onDragStart(c.id),
                      onDragEnd: onDragEnd,
                    ),
                  ),
                if (cards.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text(
                      'All placed!',
                      style: TextStyle(fontSize: 18, color: Neutral.muted),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (game.round.level.distractors > 0)
          _Bin(onDrop: onDropInBin, count: game.binned.length),
      ],
    );
  }
}

class _DraggableCard extends StatelessWidget {
  const _DraggableCard({
    super.key,
    required this.card,
    required this.game,
    required this.tilt,
    required this.width,
    required this.bounce,
    required this.onDragStart,
    required this.onDragEnd,
  });

  final PlayCard card;
  final GameState game;
  final double tilt;
  final double width;

  /// Non-zero right after this card slid back from a wrong drop; each new
  /// value replays the wiggle.
  final int bounce;
  final VoidCallback onDragStart;
  final VoidCallback onDragEnd;

  @override
  Widget build(BuildContext context) {
    final face = SentenceCard(card: card, game: game);
    return Draggable<String>(
      data: card.id,
      // The paper is to the left: a sideways drag lifts the card, an
      // up-down one scrolls the pile.
      affinity: Axis.horizontal,
      onDragStarted: onDragStart,
      onDragEnd: (_) => onDragEnd(),
      feedback: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: width,
          child: Transform.scale(
            scale: 1.04,
            child: SentenceCard(card: card, game: game, lifted: true),
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.25, child: face),
      child: TweenAnimationBuilder<double>(
        key: ValueKey(bounce),
        tween: Tween(begin: bounce == 0 ? 1 : 0, end: 1),
        duration: const Duration(milliseconds: 500),
        builder: (context, t, child) => Transform.translate(
          offset: Offset(sin(t * pi * 5) * (1 - t) * 14, 0),
          child: Transform.rotate(angle: tilt, child: child),
        ),
        child: face,
      ),
    );
  }
}

/// One sentence card, as it looks in the pile.
class SentenceCard extends StatelessWidget {
  const SentenceCard({
    super.key,
    required this.card,
    required this.game,
    this.lifted = false,
    this.fontSize = 18,
  });

  final PlayCard card;
  final GameState game;
  final bool lifted;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final level = game.round.level;
    final shade = TypeColors.of(game.template)[card.typeId];
    final colored = level.coloredCards && !card.isDistractor;
    final (tip, rest) = card.sentence.split;
    final style = TextStyle(
      fontSize: fontSize,
      height: 1.35,
      color: colored ? shade.onFill : Neutral.ink,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: colored ? shade.fill : Neutral.white,
        borderRadius: BorderRadius.circular(12),
        border: colored ? null : Border.all(color: Neutral.cardEdge, width: 2),
        boxShadow: [
          BoxShadow(
            color: Neutral.shadow,
            blurRadius: lifted ? 22 : 6,
            offset: Offset(0, lifted ? 12 : 2),
          ),
        ],
      ),
      child: Text.rich(
        TextSpan(
          style: style,
          children: [
            if (tip.isNotEmpty)
              TextSpan(
                text: tip,
                style: TextStyle(
                  fontWeight: level.boldTips ? FontWeight.w700 : null,
                ),
              ),
            TextSpan(text: rest),
          ],
        ),
      ),
    );
  }
}

class _Bin extends StatelessWidget {
  const _Bin({required this.onDrop, required this.count});

  final ValueChanged<String> onDrop;
  final int count;

  @override
  Widget build(BuildContext context) {
    return DragTarget<String>(
      key: const ValueKey('bin'),
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (d) => onDrop(d.data),
      builder: (context, candidates, _) => AnimatedScale(
        scale: candidates.isNotEmpty ? 1.04 : 1,
        duration: const Duration(milliseconds: 120),
        child: SizedBox(
          height: 76,
          child: DashedBox(
            color: Neutral.ink,
            fill: candidates.isNotEmpty ? Neutral.white : Neutral.chip,
            strokeWidth: candidates.isNotEmpty ? 3 : 2,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Icon(
                  Icons.delete_outline_rounded,
                  size: 28,
                  color: Neutral.ink,
                ),
                const SizedBox(width: 10),
                Expanded(child: Text('Doesn’t belong', style: heading(18))),
                if (count > 0)
                  Text('$count', style: heading(18, color: Neutral.muted)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
