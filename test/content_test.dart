// Every bundled template and essay is valid (assets/content/README.md).
import 'package:essay_app/core/model.dart';
import 'package:essay_app/core/palette.dart';
import 'package:essay_app/core/validate.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  final lib = loadContentFromDisk();

  test('bundled content has no problems', () {
    expect(validateLibrary(lib), isEmpty);
  });

  test('every template has at least two essays (Level 5 needs them)', () {
    for (final t in lib.templates) {
      expect(
        lib.essays.where((e) => e.templateId == t.id).length,
        greaterThanOrEqualTo(2),
        reason: t.id,
      );
    }
  });

  test('the validator finds broken essays, in plain words', () {
    final t = lib.template('poster');
    const broken = Essay(
      id: 'x',
      templateId: 'poster',
      title: 'Broken',
      paragraphs: [
        [Sentence(text: 'Hook.'), Sentence(text: 'Then this.', tip: 'Next,')],
      ],
    );
    final problems = validateEssay(broken, t);
    expect(problems, contains(contains('1 paragraphs')));
    expect(problems, contains(contains('2 sentences for 3 slots')));
    expect(problems, contains(contains('the tip “Next,”')));
  });

  test('auto-assigned colors keep each family’s shades', () {
    for (final t in lib.templates) {
      final shades = assignShades(t);
      for (final ty in t.types) {
        expect(familyShades[ty.family], contains(shades[ty.id]), reason: ty.id);
      }
      // Within a family, types get distinct shades while they last.
      for (final f in Family.values) {
        final ofFamily = [
          for (final ty in t.types)
            if (ty.family == f) shades[ty.id],
        ];
        if (ofFamily.length <= familyShades[f]!.length) {
          expect(ofFamily.toSet().length, ofFamily.length, reason: f.name);
        }
      }
    }
  });
}
