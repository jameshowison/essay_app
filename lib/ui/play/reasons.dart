/// The thesis's reasons (owner, 2026-12-18): at the end of the intro the
/// child swipes a highlighter over each reason and picks a creature for it.
/// In each body paragraph the creatures sit in the pinned thesis, and the
/// child drags the right one into the well by the topic sentence.
library;

import 'package:flutter/material.dart';

import '../../core/game.dart';
import '../../core/progress.dart';
import '../../core/reasons.dart';
import '../theme/app_theme.dart';

/// What a creature carries when dragged: its reason's index.
class ReasonToken {
  const ReasonToken(this.index);
  final int index;
}

/// The thesis text, from the essay.
String thesisText(GameState g) {
  final spot = g.template.thesisSpot!;
  return g.round.essay.paragraphs[spot.paragraph][spot.slot].text;
}

/// A creature in a round badge.
class CreatureBadge extends StatelessWidget {
  const CreatureBadge({super.key, required this.creature, this.size = 34});

  final String creature;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: Neutral.white,
      shape: BoxShape.circle,
      border: Border.all(color: Neutral.ink, width: 2),
    ),
    child: Text(creature, style: TextStyle(fontSize: size * 0.55)),
  );
}

/// The thesis with its reasons underlined, each led by its creature. In a
/// body paragraph the creatures can be dragged to the well.
/// The thesis with a creature by each reason, for the star sentence once
/// the child has chosen them: they see their creatures in the thesis before
/// moving on (owner, 2026-12-18). Null when [paragraph] isn't the thesis's,
/// or the reasons aren't in play.
Widget? thesisWithCreatures(
  GameState game,
  int paragraph,
  List<String> creatures, {
  double fontSize = 18,
}) {
  final reasons = game.round.essay.reasons;
  if (!game.round.level.reasons ||
      reasons.isEmpty ||
      creatures.length < reasons.length ||
      game.template.thesisSpot?.paragraph != paragraph) {
    return null;
  }
  return ThesisWithReasons(
    key: const ValueKey('thesis_with_creatures'),
    game: game,
    creatures: creatures,
    fontSize: fontSize,
  );
}

class ThesisWithReasons extends StatelessWidget {
  const ThesisWithReasons({
    super.key,
    required this.game,
    required this.creatures,
    this.draggable = false,
    this.fontSize = 17,
  });

  final GameState game;
  final List<String> creatures;
  final bool draggable;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final thesis = thesisText(game);
    final reasons = game.round.essay.reasons;
    // Reasons already matched to a body paragraph: their creatures go grey
    // and stay put, so the child sees which one is left (owner, 2026-12-18).
    final used = {for (final p in game.matched) ?game.round.reasonFor(p)};
    final base = TextStyle(
      fontFamily: kBodyFont,
      fontSize: fontSize,
      height: 1.6,
      color: Neutral.ink,
    );
    final spans = <InlineSpan>[];
    var at = 0;
    for (final (k, r) in reasons.indexed) {
      final i = thesis.indexOf(r, at);
      if (i < 0 || k >= creatures.length) continue;
      spans.add(TextSpan(text: thesis.substring(at, i)));
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Padding(
            padding: const EdgeInsets.only(right: 4),
            child: used.contains(k)
                ? _Greyed(
                    key: ValueKey('creature_used_$k'),
                    child: CreatureBadge(creature: creatures[k]),
                  )
                : draggable
                ? _DraggableCreature(index: k, creature: creatures[k])
                : CreatureBadge(creature: creatures[k], size: 30),
          ),
        ),
      );
      spans.add(
        TextSpan(
          text: r,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            backgroundColor: Neutral.mark,
          ),
        ),
      );
      at = i + r.length;
    }
    spans.add(TextSpan(text: thesis.substring(at)));
    return Text.rich(
      TextSpan(style: base, children: spans),
      key: const ValueKey('thesis_reasons'),
    );
  }
}

/// A used creature: grey and faded.
class _Greyed extends StatelessWidget {
  const _Greyed({super.key, required this.child});

  final Widget child;

  static const _grey = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: 0.4,
    child: ColorFiltered(colorFilter: _grey, child: child),
  );
}

class _DraggableCreature extends StatelessWidget {
  const _DraggableCreature({required this.index, required this.creature});

  final int index;
  final String creature;

  @override
  Widget build(BuildContext context) {
    final badge = CreatureBadge(creature: creature);
    return Draggable<ReasonToken>(
      key: ValueKey('creature_token_$index'),
      data: ReasonToken(index),
      feedback: Material(
        type: MaterialType.transparency,
        child: Transform.scale(scale: 1.3, child: badge),
      ),
      childWhenDragging: Opacity(opacity: 0.3, child: badge),
      child: badge,
    );
  }
}

/// The well by a body paragraph's topic sentence: empty and glowing until
/// the child drops the right reason's creature in it.
class ReasonWell extends StatelessWidget {
  const ReasonWell({
    super.key,
    required this.creature,
    required this.onDrop,
    this.size = 40,
  });

  /// The matched creature, or null while it waits.
  final String? creature;
  final ValueChanged<int> onDrop;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (creature != null) {
      return CreatureBadge(
        key: const ValueKey('reason_well'),
        creature: creature!,
        size: size,
      );
    }
    return DragTarget<ReasonToken>(
      key: const ValueKey('reason_well'),
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (d) => onDrop(d.data.index),
      builder: (context, candidates, _) => AnimatedScale(
        scale: candidates.isNotEmpty ? 1.2 : 1,
        duration: const Duration(milliseconds: 120),
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Neutral.chip,
            shape: BoxShape.circle,
            border: Border.all(color: Neutral.ink, width: 2),
            boxShadow: const [BoxShadow(color: Neutral.mark, blurRadius: 10)],
          ),
          child: Text('?', style: heading(size * 0.5)),
        ),
      ),
    );
  }
}

/// The marking step: swipe over each reason in the thesis like a
/// highlighter, then pick its creature.
class ReasonsStep extends StatefulWidget {
  const ReasonsStep({
    super.key,
    required this.game,
    required this.initial,
    required this.onDone,
  });

  final GameState game;

  /// Last time's creatures (kept for a later "same as before" option).
  final List<String> initial;
  final ValueChanged<List<String>> onDone;

  @override
  State<ReasonsStep> createState() => _ReasonsStepState();
}

class _ReasonsStepState extends State<ReasonsStep> {
  late final String thesis = thesisText(widget.game);
  late final List<String> words = thesisWords(thesis);
  late final List<String> reasons = widget.game.round.essay.reasons;
  late final List<(int, int)?> spans = reasonSpans(thesis, reasons);
  late final List<GlobalKey> wordKeys = [
    for (var i = 0; i < words.length; i++) GlobalKey(),
  ];

  /// Reasons found so far, and their creatures (null until chosen).
  late final List<bool> found = [for (final _ in reasons) false];
  late final List<String?> chosen = [for (final _ in reasons) null];

  int? _swipeFrom;
  int? _swipeTo;
  int? _picking;
  String? _note;
  int _misses = 0;

  int? _wordAt(Offset global) {
    for (final (i, k) in wordKeys.indexed) {
      final box = k.currentContext?.findRenderObject() as RenderBox?;
      if (box == null) continue;
      final rect = box.localToGlobal(Offset.zero) & box.size;
      if (rect.inflate(3).contains(global)) return i;
    }
    return null;
  }

  void _start(Offset p) => setState(() {
    _swipeFrom = _wordAt(p);
    _swipeTo = _swipeFrom;
  });

  void _move(Offset p) {
    final w = _wordAt(p);
    if (w != null && _swipeFrom != null) setState(() => _swipeTo = w);
    if (_swipeFrom == null && w != null) _start(p);
  }

  void _end() {
    final a = _swipeFrom;
    final b = _swipeTo;
    setState(() {
      _swipeFrom = null;
      _swipeTo = null;
    });
    if (a == null || b == null) return;
    final k = reasonMarked(thesis, reasons, a, b);
    setState(() {
      if (k == null) {
        _misses++;
        _note = _misses >= 2
            ? 'A reason answers “why?”. Look for the words after '
                  '“because” and “and”. Or tap Show me.'
            : 'Not quite. A reason answers “why?”. Try again.';
      } else if (found[k]) {
        _note = 'You found that one already.';
      } else {
        found[k] = true;
        _picking = k;
        _note = null;
      }
    });
  }

  void _showMe() {
    final k = found.indexOf(false);
    if (k < 0) return;
    setState(() {
      found[k] = true;
      _picking = k;
      _note = null;
    });
  }

  void _pick(String creature) {
    final k = _picking;
    if (k == null) return;
    setState(() {
      chosen[k] = creature;
      _picking = null;
    });
  }

  bool get _done => chosen.every((c) => c != null);

  @override
  Widget build(BuildContext context) {
    final lo = _swipeFrom == null || _swipeTo == null
        ? -1
        : (_swipeFrom! < _swipeTo! ? _swipeFrom! : _swipeTo!);
    final hi = lo < 0
        ? -1
        : (_swipeFrom! < _swipeTo! ? _swipeTo! : _swipeFrom!);
    int? reasonOf(int w) {
      for (final (k, s) in spans.indexed) {
        if (s != null && found[k] && w >= s.$1 && w <= s.$2) return k;
      }
      return null;
    }

    final left = found.where((f) => !f).length;
    return ColoredBox(
      color: Neutral.scrim,
      child: Center(
        child: Container(
          key: const ValueKey('reasons_step'),
          width: 720,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Neutral.sheet,
            borderRadius: BorderRadius.circular(24),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Find the reasons', style: heading(30)),
                const SizedBox(height: 6),
                Text(
                  'Your thesis gives ${reasons.length} reasons. Swipe across '
                  'each one, like a highlighter.',
                  style: const TextStyle(fontSize: 18, color: Neutral.body),
                ),
                const SizedBox(height: 18),
                GestureDetector(
                  key: const ValueKey('thesis_words'),
                  behavior: HitTestBehavior.opaque,
                  onPanStart: (d) => _start(d.globalPosition),
                  onPanUpdate: (d) => _move(d.globalPosition),
                  onPanEnd: (_) => _end(),
                  onPanCancel: _end,
                  child: Wrap(
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      for (final (i, w) in words.indexed) ...[
                        if (reasonOf(i) case final k?
                            when spans[k]!.$1 == i && chosen[k] != null)
                          Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: CreatureBadge(creature: chosen[k]!),
                          ),
                        Container(
                          key: wordKeys[i],
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: (i >= lo && i <= hi) || reasonOf(i) != null
                                ? Neutral.mark
                                : null,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            w,
                            key: ValueKey('word_$i'),
                            style: TextStyle(
                              fontFamily: kBodyFont,
                              fontSize: 24,
                              color: Neutral.ink,
                              fontWeight: reasonOf(i) != null
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (_picking != null) ...[
                  Text(
                    'Pick a creature for reason ${_picking! + 1}',
                    style: heading(20, weight: 600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final (i, c) in kCreatures.indexed)
                        if (!chosen.contains(c))
                          InkWell(
                            key: ValueKey('creature_$i'),
                            customBorder: const CircleBorder(),
                            onTap: () => _pick(c),
                            child: CreatureBadge(creature: c, size: 52),
                          ),
                    ],
                  ),
                ] else if (_note != null)
                  Text(
                    _note!,
                    key: const ValueKey('reasons_note'),
                    style: const TextStyle(fontSize: 18, color: Neutral.body),
                  )
                else if (left > 0)
                  Text(
                    left == reasons.length
                        ? 'Find reason 1.'
                        : '$left more to find.',
                    style: const TextStyle(fontSize: 18, color: Neutral.body),
                  ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (!_done)
                      TextButton(
                        key: const ValueKey('reasons_show'),
                        onPressed: _picking == null ? _showMe : null,
                        child: const Text('Show me'),
                      ),
                    const SizedBox(width: 12),
                    FilledButton(
                      key: const ValueKey('reasons_done'),
                      onPressed: _done
                          ? () => widget.onDone(chosen.cast<String>())
                          : null,
                      child: const Text('Done'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
