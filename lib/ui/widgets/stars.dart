import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// 1–3 stars, in ink: filled vs outlined. Never gold, because color only
/// means sentence type (and Hook is yellow).
class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.stars, this.size = 22});

  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$stars of 3 stars',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Icon(
              i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
              size: size,
              color: i < stars ? Neutral.ink : Neutral.greyed,
            ),
        ],
      ),
    );
  }
}
