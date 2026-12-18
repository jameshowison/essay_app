import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/game.dart';
import '../theme/app_theme.dart';

/// Stand-in for the curated cheer GIFs (DESIGN.md §5), which aren't chosen
/// yet: confetti in the paragraph's own type colors around a sprout.
class CheerBurst extends StatefulWidget {
  const CheerBurst({super.key, required this.colors, this.size = 180});

  final List<Color> colors;
  final double size;

  @override
  State<CheerBurst> createState() => _CheerBurstState();
}

class _CheerBurstState extends State<CheerBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => CustomPaint(
          painter: _ConfettiPainter(_c.value, widget.colors),
          child: Center(
            child: Transform.scale(
              scale: 0.9 + 0.15 * sin(_c.value * 2 * pi),
              child: Text('🌱', style: TextStyle(fontSize: widget.size * 0.38)),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t, this.colors);

  final double t;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (colors.isEmpty) return;
    final c = size.center(Offset.zero);
    const n = 18;
    for (var i = 0; i < n; i++) {
      final phase = (t + i / n) % 1.0;
      final angle = i * 2 * pi / n + i * 0.37;
      final r = size.width * (0.18 + 0.32 * phase);
      final p = c + Offset(cos(angle), sin(angle)) * r;
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(angle + phase * 6);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-7, -4, 14, 8),
          const Radius.circular(2),
        ),
        Paint()..color = colors[i % colors.length].withValues(alpha: 1 - phase),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}

/// The quick cheer after a paragraph (DESIGN.md §5): a short burst,
/// "Body 1 done!", the paragraph's colors, and an "On to …" button.
class QuickCheer extends StatelessWidget {
  const QuickCheer({
    super.key,
    required this.game,
    required this.paragraph,
    required this.onContinue,
  });

  final GameState game;
  final int paragraph;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final t = game.template;
    final colors = TypeColors.of(t);
    final spec = t.paragraphs[paragraph];
    final shades = [for (final s in spec.slots) colors[s].fill];
    final next = game.nextUnfinished;
    return ColoredBox(
      color: Neutral.scrim,
      child: Center(
        child: Container(
          key: const ValueKey('quick_cheer'),
          width: 420,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Neutral.sheet,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CheerBurst(colors: shades, size: 150),
              const SizedBox(height: 8),
              Text('${spec.name} done!', style: heading(30)),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final c in shades)
                    Container(
                      width: 44,
                      height: 12,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: c,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 22),
              FilledButton(
                key: const ValueKey('cheer_continue'),
                onPressed: onContinue,
                child: Text(
                  next == null
                      ? 'See your work'
                      : 'On to ${t.paragraphs[next].name}',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
