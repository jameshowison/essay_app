import 'package:flutter/material.dart';

import '../../core/model.dart';
import '../theme/app_theme.dart';

/// Placed sentences running together as one paragraph, the first line
/// indented. Each sentence is a highlight only as long as its real text,
/// wrapping like the poster; its tip is in the type's darker shade.
/// No names inside the paragraph (DESIGN.md §3).
///
/// Highlights are painted as rounded bands behind each line, with a gap
/// between lines, rather than with TextStyle.backgroundColor (which fills
/// the whole line height, so lines merge into one block).
class RunningParagraph extends StatelessWidget {
  const RunningParagraph({
    super.key,
    required this.sentences,
    required this.colors,
    this.fontSize = 24,
    this.textKey,
    this.indent = true,
  });

  /// Indent the first line, as a paragraph. Off for a quoted sentence.
  final bool indent;

  /// (type id, sentence), in slot order.
  final List<(String, Sentence)> sentences;
  final TypeColors colors;
  final double fontSize;
  final Key? textKey;

  /// The paragraph as plain text (for semantics, tests and read-aloud).
  String get plainText => sentences.map((e) => e.$2.text).join(' ');

  @override
  Widget build(BuildContext context) {
    if (sentences.isEmpty) return const SizedBox.shrink();
    final base = TextStyle(
      fontFamily: kBodyFont,
      fontSize: fontSize,
      height: 1.9,
      color: Neutral.ink,
    );
    // Two em spaces indent the first line.
    final spans = <TextSpan>[if (indent) const TextSpan(text: '\u2003\u2003')];
    final bands = <(int, int, Color)>[];
    var at = indent ? 2 : 0;
    for (final (i, (typeId, s)) in sentences.indexed) {
      final shade = colors[typeId];
      final (tip, rest) = s.split;
      if (i > 0) {
        spans.add(const TextSpan(text: ' '));
        at += 1;
      }
      if (tip.isNotEmpty) {
        spans.add(
          TextSpan(
            text: tip,
            style: TextStyle(color: shade.onDark, fontWeight: FontWeight.w700),
          ),
        );
        bands.add((at, at + tip.length, shade.dark));
        at += tip.length;
      }
      spans.add(
        TextSpan(
          text: rest,
          style: TextStyle(color: shade.onFill),
        ),
      );
      bands.add((at, at + rest.length, shade.fill));
      at += rest.length;
    }
    final span = TextSpan(style: base, children: spans);
    return Semantics(
      label: plainText,
      child: LayoutBuilder(
        key: textKey,
        builder: (context, c) {
          final tp = TextPainter(
            text: span,
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout(maxWidth: c.maxWidth);
          return CustomPaint(
            size: Size(c.maxWidth, tp.height),
            painter: _BandPainter(tp, bands, fontSize),
          );
        },
      ),
    );
  }
}

class _BandPainter extends CustomPainter {
  _BandPainter(this.tp, this.bands, this.fontSize);

  final TextPainter tp;
  final List<(int, int, Color)> bands;
  final double fontSize;

  @override
  void paint(Canvas canvas, Size size) {
    final bandHeight = fontSize * 1.45;
    for (final (start, end, color) in bands) {
      final paint = Paint()..color = color;
      for (final b in tp.getBoxesForSelection(
        TextSelection(baseOffset: start, extentOffset: end),
      )) {
        final r = b.toRect();
        if (r.width < 1) continue;
        final cy = r.center.dy;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(
              r.left - 2,
              cy - bandHeight / 2,
              r.right + 2,
              cy + bandHeight / 2,
            ),
            const Radius.circular(5),
          ),
          paint,
        );
      }
    }
    tp.paint(canvas, Offset.zero);
  }

  @override
  bool shouldRepaint(_BandPainter old) => old.tp != tp;
}
