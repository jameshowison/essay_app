import 'package:essay_app/core/game.dart';
import 'package:essay_app/core/levels.dart';
import 'package:essay_app/core/model.dart';
import 'package:essay_app/core/progress.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  final lib = loadContentFromDisk();
  final t = lib.template('poster');
  final libraries = lib.essay('libraries');
  final uniforms = lib.essay('uniforms');

  Round round(int level, {Essay? essay}) => Round.build(
    template: t,
    essay: essay ?? libraries,
    level: LevelSpec.of(level),
    distractorSource: uniforms,
  );

  /// Places every card of the current paragraph in slot order.
  GameState fillCurrent(GameState g) {
    final p = g.current;
    while (g.nextSlot(p) != null) {
      final s = g.nextSlot(p)!;
      final r = g.dropOnSlot('p${p}s$s');
      expect(r.ok, isTrue, reason: 'p${p}s$s');
      g = r.state;
    }
    return g;
  }

  test('levels 1–2 play the intro, level 3 the first body paragraph', () {
    expect(round(1).scope, [0]);
    expect(round(2).scope, [0]);
    expect(round(3).scope, [1]);
    expect(round(4).scope, [0, 1, 2, 3]);
    expect(round(4).totalSlots, 14);
  });

  test('a correct drop fills the next slot; finishing the paragraph '
      'finishes level 1', () {
    var g = round(1).start();
    expect(g.pile.length, 3);
    g = fillCurrent(g);
    expect(g.isParagraphDone(0), isTrue);
    expect(g.isLevelDone, isTrue);
    expect(g.wrongDrops, 0);
    expect(starsFor(g.wrongDrops), 3);
  });

  test('a wrong type bounces back with the type’s job as the hint', () {
    final g = round(1).start();
    final r = g.dropOnSlot('p0s2'); // Thesis on the Hook slot
    expect(r.ok, isFalse);
    expect(r.hint, contains('Thesis'));
    expect(r.hint, contains('your big answer'));
    expect(r.state.wrongDrops, 1);
    expect(r.state.placed[0], isEmpty);
    expect(r.state.pile.map((c) => c.id), contains('p0s2'));
  });

  test('a custom hint replaces the default', () {
    final custom = Essay(
      id: 'c',
      templateId: 'poster',
      title: 'C',
      paragraphs: [
        for (final p in libraries.paragraphs)
          [
            for (final s in p)
              Sentence(text: s.text, tip: s.tip, hint: 'Custom!'),
          ],
      ],
    );
    final r = round(1, essay: custom).start().dropOnSlot('p0s1');
    expect(r.hint, 'Custom!');
  });

  test('level 4: right type from another paragraph is wrong, and says '
      'where it belongs', () {
    var g = round(4).start();
    g = fillCurrent(g); // intro
    g = g.jumpTo(1);
    final r = g.dropOnSlot('p2s0'); // Body 2's topic on Body 1's topic slot
    expect(r.ok, isFalse);
    expect(r.hint, contains('Body 2'));
  });

  test('level 4 pile holds this paragraph plus one later sentence', () {
    final g = round(4).start();
    final pile = g.pile;
    expect(pile.where((c) => c.paragraph == 0).length, 3);
    expect(pile.where((c) => c.paragraph > 0).length, 1);
  });

  test('level 5: distractors go in the bin, not on the page', () {
    var g = round(5).start();
    final distractors = g.pile.where((c) => c.isDistractor).toList();
    expect(distractors, hasLength(2));
    expect(distractors.first.fromEssay, uniforms.title);

    final onPage = g.dropOnSlot(distractors.first.id);
    expect(onPage.ok, isFalse);
    expect(onPage.hint, contains('Doesn’t belong'));

    final realInBin = g.dropOnBin('p0s0');
    expect(realInBin.ok, isFalse);

    g = fillCurrent(g);
    expect(g.isParagraphDone(0), isFalse, reason: 'distractors still in pile');
    for (final d in distractors) {
      final r = g.dropOnBin(d.id);
      expect(r.ok, isTrue);
      g = r.state;
    }
    expect(g.isParagraphDone(0), isTrue);
  });

  test('repeated types are interchangeable unless order matters', () {
    const tpl = EssayTemplate(
      id: 't',
      name: 'T',
      types: [
        SentenceType(id: 'a', name: 'A', job: 'a', family: Family.body),
        SentenceType(id: 'd', name: 'Detail', job: 'd', family: Family.body),
      ],
      paragraphs: [
        ParagraphSpec(
          id: 'p',
          name: 'P',
          family: Family.body,
          slots: ['a', 'd', 'd'],
        ),
      ],
    );
    const ordered = EssayTemplate(
      id: 't',
      name: 'T',
      types: [
        SentenceType(id: 'a', name: 'A', job: 'a', family: Family.body),
        SentenceType(id: 'd', name: 'Detail', job: 'd', family: Family.body),
      ],
      paragraphs: [
        ParagraphSpec(
          id: 'p',
          name: 'P',
          family: Family.body,
          slots: ['a', 'd', 'd'],
          orderMatters: true,
          orderReason: 'First things first.',
        ),
      ],
    );
    const essay = Essay(
      id: 'e',
      templateId: 't',
      title: 'E',
      paragraphs: [
        [Sentence(text: 'A.'), Sentence(text: 'D1.'), Sentence(text: 'D2.')],
      ],
    );
    GameState start(EssayTemplate tp) => Round.build(
      template: tp,
      essay: essay,
      level: LevelSpec.of(1),
    ).start().dropOnSlot('p0s0').state;

    expect(start(tpl).dropOnSlot('p0s2').ok, isTrue);
    final r = start(ordered).dropOnSlot('p0s2');
    expect(r.ok, isFalse);
    expect(r.hint, 'First things first.');
  });

  test('the shuffle is stable for a given essay and level', () {
    expect(
      round(4).cards.map((c) => c.id).toList(),
      round(4).cards.map((c) => c.id).toList(),
    );
  });

  test('progress keeps the best stars and unlocks the next level', () {
    var p = const Progress();
    expect(p.isUnlocked('libraries', 1), isTrue);
    expect(p.isUnlocked('libraries', 2), isFalse);
    p = p.record('libraries', 1, 2);
    expect(p.isUnlocked('libraries', 2), isTrue);
    p = p.record('libraries', 1, 1);
    expect(p.starsFor('libraries', 1), 2);
    final back = Progress.fromJson(p.toJson());
    expect(back.starsFor('libraries', 1), 2);
  });
}
