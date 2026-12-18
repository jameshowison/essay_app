import 'dart:ui';

/// Parses the small subset of SVG path data the axolotl spec uses
/// (M m L l H h V v Q q Z z), so the painter can quote the spec's path
/// strings verbatim (docs/design/axolotl-sprites/SPEC.md).
Path svgPath(String d) {
  final path = Path();
  final tokens = RegExp(
    r'[A-Za-z]|-?\d*\.?\d+(?:e-?\d+)?',
  ).allMatches(d).map((m) => m[0]!).toList();
  var i = 0;
  var cmd = '';
  var x = 0.0, y = 0.0, startX = 0.0, startY = 0.0;
  double num() => double.parse(tokens[i++]);
  bool isCmd(String t) => RegExp(r'^[A-Za-z]$').hasMatch(t);

  while (i < tokens.length) {
    if (isCmd(tokens[i])) {
      cmd = tokens[i++];
      if (cmd == 'Z' || cmd == 'z') {
        path.close();
        x = startX;
        y = startY;
        continue;
      }
    }
    final rel = cmd == cmd.toLowerCase();
    switch (cmd.toUpperCase()) {
      case 'M':
        final nx = num(), ny = num();
        x = rel ? x + nx : nx;
        y = rel ? y + ny : ny;
        path.moveTo(x, y);
        startX = x;
        startY = y;
        // Further pairs after M are implicit line-tos.
        cmd = rel ? 'l' : 'L';
      case 'L':
        final nx = num(), ny = num();
        x = rel ? x + nx : nx;
        y = rel ? y + ny : ny;
        path.lineTo(x, y);
      case 'H':
        final nx = num();
        x = rel ? x + nx : nx;
        path.lineTo(x, y);
      case 'V':
        final ny = num();
        y = rel ? y + ny : ny;
        path.lineTo(x, y);
      case 'Q':
        var cx = num(), cy = num(), nx = num(), ny = num();
        if (rel) {
          cx += x;
          cy += y;
          nx += x;
          ny += y;
        }
        path.quadraticBezierTo(cx, cy, nx, ny);
        x = nx;
        y = ny;
      default:
        throw FormatException('Unsupported path command "$cmd" in "$d"');
    }
  }
  return path;
}
