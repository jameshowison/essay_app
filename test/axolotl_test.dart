import 'package:essay_app/ui/celebrate/axolotl_sprite.dart';
import 'package:essay_app/ui/celebrate/svg_path.dart';
import 'package:essay_app/ui/theme/axolotl_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the path parser handles the spec’s commands', () {
    final p = svgPath('M116 112 Q150 94 178 124 Q152 110 124 118 Z');
    final b = p.getBounds();
    expect(b.left, 116);
    expect(b.right, closeTo(178, 0.01));
    // Relative moves and lines, and implicit line-tos after M.
    final toes = svgPath('M74 144 l-4 1 M75 145 l-2 4');
    expect(toes.getBounds().left, 70);
    expect(svgPath('M100 48 v-28').getBounds().top, 20);
    expect(() => svgPath('M0 0 A1 1 0 0 0 2 2'), throwsFormatException);
  });

  test('each child keeps the same morph', () {
    expect(morphFor('ana').id, morphFor('ana').id);
    final seen = {for (var i = 0; i < 40; i++) morphFor('kid$i').id};
    expect(seen.length, AxolotlMorph.all.length);
  });

  testWidgets('every morph × pose paints, still and animated', (tester) async {
    for (final reduceMotion in [false, true]) {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: reduceMotion),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Wrap(
              children: [
                for (final m in AxolotlMorph.all)
                  for (final p in AxolotlPose.values)
                    AxolotlSprite(
                      morph: m,
                      pose: p,
                      accents: const [Colors.black],
                      labels: const ['intro', 'body 1', 'body 2', 'conclusion'],
                      width: 120,
                    ),
              ],
            ),
          ),
        ),
      );
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 97));
      }
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox());
  });
}
