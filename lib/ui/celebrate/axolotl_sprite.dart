/// The axolotl celebration sprites, drawn in Flutter from
/// docs/design/axolotl-sprites/SPEC.md (the animated SVGs there use CSS
/// animation and custom properties, which Flutter's SVG renderers don't
/// support). Coordinates, paths and timings are the spec's, in its
/// 200 × 170 viewBox; the widget scales it to any size.
///
/// Extending the set (SPEC.md, "Extending the set"): a new morph is a new
/// [AxolotlMorph] in lib/ui/theme/axolotl_colors.dart; a new pose is a new
/// [AxolotlPose] plus its props and face in [_AxolotlPainter].
library;

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme/app_theme.dart';
import '../theme/axolotl_colors.dart';
import 'svg_path.dart';

enum AxolotlPose {
  /// Floating paragraph names, "= essay!" (the Math Lady riff).
  calculating,

  /// Bursts and dots around wide eyes.
  mindBlown,

  /// Bobbing, eyes closed, confetti falling.
  dancing,
}

/// The morph a child sees: stable per profile, so each child has "their"
/// axolotl.
AxolotlMorph morphFor(String profileId) {
  var h = 0;
  for (final c in profileId.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return AxolotlMorph.all[h % AxolotlMorph.all.length];
}

class AxolotlSprite extends StatefulWidget {
  const AxolotlSprite({
    super.key,
    required this.morph,
    required this.pose,
    required this.accents,
    this.labels = const [],
    this.width = 200,
  });

  final AxolotlMorph morph;
  final AxolotlPose pose;

  /// Prop colors: the finished paragraph(s)' sentence-type colors, so color
  /// still only means sentence type.
  final List<Color> accents;

  /// Calculating: paragraph names to float around the head.
  final List<String> labels;
  final double width;

  @override
  State<AxolotlSprite> createState() => _AxolotlSpriteState();
}

class _AxolotlSpriteState extends State<AxolotlSprite>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(
    (elapsed) => setState(() => _t = elapsed.inMicroseconds / 1e6),
  );
  double _t = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect "reduce motion": hold a still, readable frame.
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still && _ticker.isActive) _ticker.stop();
    if (!still && !_ticker.isActive) _ticker.start();
    if (still) _t = 0.6;
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title =
        '${widget.morph.name} axolotl: ${switch (widget.pose) {
          AxolotlPose.calculating => 'calculating',
          AxolotlPose.mindBlown => 'mind blown',
          AxolotlPose.dancing => 'dancing',
        }}';
    return Semantics(
      image: true,
      label: title,
      child: SizedBox(
        width: widget.width,
        height: widget.width * 170 / 200,
        child: CustomPaint(
          painter: _AxolotlPainter(
            t: _t,
            morph: widget.morph,
            pose: widget.pose,
            accents: widget.accents.isEmpty
                ? const [Neutral.ink]
                : widget.accents,
            labels: widget.labels,
          ),
        ),
      ),
    );
  }
}

// ---- Timing, from SPEC.md "Animation" -------------------------------------

double _phase(double t, double dur, [double delay = 0]) =>
    t < delay ? 0 : ((t - delay) % dur) / dur;

/// 0 at the ends, 1 in the middle, eased (CSS ease-in-out on a 0/50/100
/// keyframe set).
double _swing(double p) => (1 - cos(2 * pi * p)) / 2;

const _deg = pi / 180;

// ---- Shared parts, from SPEC.md "Shared parts" ----------------------------

final _stalk = svgPath('M0 0 L-24 0');
final _ticks = svgPath(
  'M-8 0 l-4 -5 M-8 0 l-4 5 M-14 0 l-4 -5 M-14 0 l-4 5 M-20 0 l-4 -5 M-20 0 l-4 5',
);
final _dorsal = svgPath('M116 112 Q150 94 178 124 Q152 110 124 118 Z');
final _tail = svgPath('M126 118 Q160 112 176 126 Q158 138 126 134 Z');
final _ventral = svgPath('M120 130 Q156 148 178 128');
final _legs = svgPath('M84 132 l-8 10 M116 134 l6 10');
final _toes = svgPath(
  'M74 144 l-4 1 M75 145 l-2 4 M77 145 l1 4 M122 146 l-1 4 M124 146 l3 3 M124 145 l4 0',
);
final _calcMouth = svgPath('M88 99 Q100 102 112 99');
final _closedEyes = svgPath('M78 85 q4 -5 8 0 M114 85 q4 -5 8 0');
final _smile = svgPath('M82 96 Q100 110 118 96');
final _bursts = svgPath('M100 48 v-28 M78 54 l-16 -20 M122 54 l16 -20');

/// Calculating label anchors: intro, body ¶1, body ¶2, body ¶3, conclusion
/// (x, y, delay).
const _labelSpots = [
  (8.0, 22.0, 0.0),
  (140.0, 22.0, 0.5),
  (6.0, 118.0, 1.0),
  (142.0, 160.0, 1.5),
  (70.0, 18.0, 0.8),
];

/// Confetti: two staggered sets of 6 × 10 rects (x, y).
const _confetti = [
  [(20.0, 0.0), (60.0, -30.0), (150.0, -10.0), (185.0, -50.0)],
  [(40.0, -20.0), (120.0, 0.0), (90.0, -40.0), (170.0, -25.0)],
];

class _AxolotlPainter extends CustomPainter {
  _AxolotlPainter({
    required this.t,
    required this.morph,
    required this.pose,
    required this.accents,
    required this.labels,
  });

  final double t;
  final AxolotlMorph morph;
  final AxolotlPose pose;
  final List<Color> accents;
  final List<String> labels;

  Paint _fill(Color c) => Paint()..color = c;
  Paint _stroke(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 200, size.height / 170);
    canvas.clipRRect(RRect.fromLTRBR(0, 0, 200, 170, const Radius.circular(8)));
    canvas.drawRect(const Rect.fromLTWH(0, 0, 200, 170), _fill(Neutral.sheet));

    switch (pose) {
      case AxolotlPose.calculating:
        _labelsLayer(canvas);
        _axolotl(canvas, wiggle: 0.9);
        _calcFace(canvas);
      case AxolotlPose.mindBlown:
        _boom(canvas);
        _axolotl(canvas, wiggle: 0.45);
        _mindBlownFace(canvas);
      case AxolotlPose.dancing:
        _confettiLayer(canvas);
        canvas.save();
        final p = _swing(_phase(t, 1.0));
        canvas.translate(100, 120);
        canvas.translate(0, -10 * p);
        canvas.rotate((-4 + 8 * p) * _deg);
        canvas.translate(-100, -120);
        _axolotl(canvas, wiggle: 0.45);
        _danceFace(canvas);
        canvas.restore();
    }
    canvas.restore();
  }

  // Gills, then body. [wiggle] is the gill period: 0.9 s calm, 0.45 s excited.
  void _axolotl(Canvas canvas, {required double wiggle}) {
    final angle = -7 * cos(2 * pi * _phase(t, wiggle)) * _deg;
    for (final right in [false, true]) {
      canvas.save();
      canvas.translate(right ? 132 : 68, 78);
      if (right) canvas.scale(-1, 1);
      canvas.rotate(angle);
      _gillCluster(canvas);
      canvas.restore();
    }
    _body(canvas);
  }

  void _gillCluster(Canvas canvas) {
    void frond() {
      canvas.drawPath(_stalk, _stroke(morph.gill, 3.5));
      canvas.drawPath(_ticks, _stroke(morph.gill, 2));
    }

    canvas.save();
    canvas.rotate(32 * _deg);
    frond();
    canvas.restore();
    canvas.save();
    canvas.translate(-2, 6);
    frond();
    canvas.restore();
    canvas.save();
    canvas.translate(0, 12);
    canvas.rotate(-30 * _deg);
    frond();
    canvas.restore();
  }

  void _body(Canvas canvas) {
    canvas.drawPath(_dorsal, _fill(morph.light));
    canvas.drawPath(_dorsal, _stroke(morph.line, 0.8));
    canvas.drawPath(_tail, _fill(morph.skin));
    canvas.drawPath(_ventral, _stroke(morph.line, 0.8));
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(104, 124), width: 60, height: 34),
      _fill(morph.skin),
    );
    canvas.drawPath(_legs, _stroke(morph.skin, 7));
    canvas.drawPath(_toes, _stroke(morph.line, 2));
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(100, 88), width: 70, height: 50),
      _fill(morph.skin),
    );
  }

  void _calcFace(Canvas canvas) {
    for (final x in [82.0, 118.0]) {
      canvas.drawCircle(Offset(x, 84), 3.5, _fill(morph.eye));
      if (morph.ring != null) {
        canvas.drawCircle(Offset(x, 84), 3.5, _stroke(morph.ring!, 1.5));
      }
      canvas.drawCircle(Offset(x + 1.5, 83), 1, _fill(AxolotlFace.eyeWhite));
    }
    canvas.drawPath(_calcMouth, _stroke(morph.mouth, 2));
  }

  void _mindBlownFace(Canvas canvas) {
    for (final x in [82.0, 118.0]) {
      canvas.drawCircle(Offset(x, 84), 6.5, _fill(AxolotlFace.eyeWhite));
      canvas.drawCircle(Offset(x, 84), 6.5, _stroke(AxolotlFace.eyeOutline, 1));
      canvas.drawCircle(Offset(x, 84), 2.5, _fill(morph.eye));
    }
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(100, 100), width: 12, height: 13),
      _fill(morph.mouth),
    );
  }

  void _danceFace(Canvas canvas) {
    canvas.drawPath(_closedEyes, _stroke(morph.mouth, 2.5));
    canvas.drawPath(_smile, _stroke(morph.mouth, 2.5));
    for (final x in [74.0, 126.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 95), width: 9, height: 6),
        _fill(morph.cheek),
      );
    }
  }

  // Mind blown: bursts, then dots 0.4 s later; scale 0.3 → 1.4 about
  // (100, 60), fading in to 60% then out.
  void _boom(Canvas canvas) {
    void layer(double delay, void Function(double opacity) draw) {
      final p = _phase(t, 1.6, delay);
      final eased = 1 - pow(1 - p, 2).toDouble(); // ease-out
      final scale = 0.3 + 1.1 * eased;
      final opacity = p < 0.6 ? p / 0.6 : 1 - (p - 0.6) / 0.4;
      canvas.save();
      canvas.translate(100, 60);
      canvas.scale(scale);
      canvas.translate(-100, -60);
      draw(opacity.clamp(0, 1));
      canvas.restore();
    }

    layer(0, (o) {
      canvas.drawPath(_bursts, _stroke(accents.first.withValues(alpha: o), 4));
    });
    layer(0.4, (o) {
      final paint = _fill(accents.last.withValues(alpha: o));
      canvas.drawCircle(const Offset(58, 28), 5, paint);
      canvas.drawCircle(const Offset(144, 26), 5, paint);
      canvas.drawCircle(const Offset(100, 12), 4, paint);
    });
  }

  void _confettiLayer(Canvas canvas) {
    var k = 0;
    for (final (set, rects) in _confetti.indexed) {
      final dy = -20 + 190 * _phase(t, 2.2, set * 1.1);
      for (final (x, y) in rects) {
        canvas.drawRect(
          Rect.fromLTWH(x, y + dy, 6, 10),
          _fill(accents[k++ % accents.length]),
        );
      }
    }
  }

  // Calculating: paragraph names float (translateY 0 ↔ −8, opacity
  // 0.35 ↔ 1, 2.4 s, staggered), plus "= essay!".
  void _labelsLayer(Canvas canvas) {
    final names = _placeLabels(labels);
    for (final (i, name) in names.indexed) {
      if (name == null) continue;
      final (x, y, delay) = _labelSpots[i];
      _floatText(canvas, name, x, y, delay, 11, FontWeight.w400);
    }
    _floatText(canvas, '= essay!', 10, 160, 2, 12, FontWeight.w700);
  }

  /// First paragraph -> the intro spot, last -> the conclusion spot,
  /// middle ones fill the body spots.
  static List<String?> _placeLabels(List<String> names) {
    final spots = List<String?>.filled(_labelSpots.length, null);
    if (names.isEmpty) return spots;
    spots[0] = names.first;
    if (names.length > 1) spots[4] = names.last;
    final middle = names.length > 2
        ? names.sublist(1, names.length - 1)
        : const <String>[];
    for (var i = 0; i < middle.length && i < 3; i++) {
      spots[1 + i] = middle[i];
    }
    return spots;
  }

  void _floatText(
    Canvas canvas,
    String text,
    double x,
    double baseline,
    double delay,
    double size,
    FontWeight weight,
  ) {
    final p = t < delay ? 0.0 : _swing(_phase(t, 2.4, delay));
    final opacity = t < delay ? 1.0 : 0.35 + 0.65 * p;
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: kBodyFont,
          fontSize: size,
          fontWeight: weight,
          color: Neutral.ink.withValues(alpha: opacity),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final ascent = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    tp.paint(canvas, Offset(x, baseline - ascent - 8 * p));
  }

  @override
  bool shouldRepaint(_AxolotlPainter old) =>
      old.t != t ||
      old.morph != morph ||
      old.pose != pose ||
      old.accents != accents ||
      old.labels != labels;
}

/// The app logo: a variant of the leucistic "calculating" sprite (owner,
/// 2026-12-18). The floating paragraph names become three floating pills in
/// the intro, body and conclusion family colors (the essay's parts adding
/// up), because text is illegible at icon sizes. Square and static.
///
/// [background] false and [inset] < 1 make the Android adaptive-icon
/// foreground (content in the safe zone, transparent around it).
class AxolotlLogoPainter extends CustomPainter {
  AxolotlLogoPainter({this.background = true, this.inset = 0.86});

  final bool background;
  final double inset;

  static const _morph = 'leucistic';

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    if (background) {
      canvas.drawRect(Offset.zero & size, Paint()..color = Neutral.paper);
    }
    canvas.save();
    // Centre a 150 × 150 window of the sprite's viewBox, scaled by [inset].
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(s * inset / 150);
    canvas.translate(-109, -91);
    final shades = TypeColors.ofFamilies();
    for (final (i, c) in shades.indexed) {
      final x = 56.0 + 40 * i;
      final y = i == 1 ? 31.0 : 37.0;
      canvas.drawRRect(
        RRect.fromLTRBR(x, y, x + 26, y + 10, const Radius.circular(5)),
        Paint()..color = c,
      );
    }
    final figure = _AxolotlPainter(
      t: 0,
      morph: AxolotlMorph.all.firstWhere((m) => m.id == _morph),
      pose: AxolotlPose.calculating,
      accents: shades,
      labels: const [],
    );
    figure._axolotl(canvas, wiggle: 0.9);
    figure._calcFace(canvas);
    canvas.restore();
  }

  @override
  bool shouldRepaint(AxolotlLogoPainter old) =>
      old.background != background || old.inset != inset;
}

/// The logo as a widget (profile picker title).
class AxolotlLogo extends StatelessWidget {
  const AxolotlLogo({super.key, this.size = 120});

  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: 'Grow Your Essay logo: an axolotl',
    child: ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.22),
      child: CustomPaint(
        size: Size.square(size),
        painter: AxolotlLogoPainter(),
      ),
    ),
  );
}
