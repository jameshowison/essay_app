import 'dart:ui';

import 'package:flutter/material.dart';

/// A rounded box with a dashed (or solid) border, an optional fill and an
/// optional glow. Used for empty slots, later pills and not-started bars.
class DashedBox extends StatelessWidget {
  const DashedBox({
    super.key,
    required this.color,
    this.fill,
    this.glow,
    this.radius = 10,
    this.strokeWidth = 2.5,
    this.dashed = true,
    this.child,
    this.padding = EdgeInsets.zero,
  });

  final Color color;
  final Color? fill;
  final Color? glow;
  final double radius;
  final double strokeWidth;
  final bool dashed;
  final Widget? child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [if (glow != null) BoxShadow(color: glow!, spreadRadius: 4)],
      ),
      child: CustomPaint(
        foregroundPainter: _DashPainter(
          color: color,
          radius: radius,
          strokeWidth: strokeWidth,
          dashed: dashed,
        ),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  _DashPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
    required this.dashed,
  });

  final Color color;
  final double radius;
  final double strokeWidth;
  final bool dashed;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final inset = strokeWidth / 2;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        inset,
        inset,
        size.width - strokeWidth,
        size.height - strokeWidth,
      ),
      Radius.circular(radius),
    );
    if (!dashed) {
      canvas.drawRRect(rrect, paint);
      return;
    }
    final dash = strokeWidth * 2.6;
    final gap = strokeWidth * 2;
    for (final PathMetric m in (Path()..addRRect(rrect)).computeMetrics()) {
      for (var d = 0.0; d < m.length; d += dash + gap) {
        canvas.drawPath(m.extractPath(d, d + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.strokeWidth != strokeWidth ||
      old.dashed != dashed;
}
