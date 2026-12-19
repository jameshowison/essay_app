import 'package:essay_app/core/game.dart';
import 'package:essay_app/core/levels.dart';
import 'package:essay_app/core/model.dart';
import 'package:essay_app/core/progress.dart';
import 'package:essay_app/core/reasons.dart';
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
      final r = g.dropOnSlot('p${p}s$s', slot: s);
      expect(r.ok, isTrue, reason: 'p${p}s$s');
      g = r.state;
    }
    return g;
  }

  test('levels 1–2 play the intro, 3 the body, 4 the conclusion, 5–6 '
      'everything', () {
    expect(LevelSpec.all, hasLength(6));
    expect(round(1).scope, [0]);
    expect(round(2).scope, [0]);
    expect(round(3).scope, [1, 2]);
    expect(round(4).scope, [3]);
    expect(round(4).level.boldTips, isTrue);
    expect(round(5).scope, [0, 1, 2, 3]);
    expect(round(5).totalSlots, 14);
    expect(round(6).scope, [0, 1, 2, 3]);
  });

  test('the thesis is the intro’s spotlight; each paragraph has one', () {
    final t = round(1).template;
    expect(t.thesisSpot, (paragraph: 0, slot: 2));
    for (final p in t.paragraphs) {
      expect(p.spotlightSlot, isNotNull, reason: p.name);
      expect(p.spotlightWhy, isNotEmpty);
    }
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

  test('level 1: every empty box takes its own sentence, in any order; '
      'another box sends the card back, no hint, no mistake', () {
    var g = round(1).start();
    expect(g.glowSlot(0), isNull);
    expect(g.targetSlot('p0s2'), 2);
    final wrong = g.dropOnSlot('p0s2', slot: 0); // Thesis on the Hook box
    expect(wrong.ok, isFalse);
    expect(wrong.hint, isNull);
    expect(wrong.state.wrongDrops, 0);
    expect(wrong.state.placed[0], isEmpty);
    g = g.dropOnSlot('p0s2', slot: 2).state; // the thesis first
    expect(g.filledSlots(0), {2});
    expect(g.nextSlot(0), 0);
    expect(g.targetSlot('p0s2'), isNull);
    g = g.dropOnSlot('p0s0', slot: 0).state;
    g = g.dropOnSlot('p0s1', slot: 1).state;
    expect(
      [for (final (s, c) in g.placedBySlot(0)) (s, c.id)],
      [(0, 'p0s0'), (1, 'p0s1'), (2, 'p0s2')],
    );
    expect(g.isLevelDone, isTrue);
    expect(g.wrongDrops, 0);
  });

  test('a wrong type bounces back with the type’s job as the hint', () {
    final g = round(2).start();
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
    final r = round(2, essay: custom).start().dropOnSlot('p0s1');
    expect(r.hint, 'Custom!');
  });

  test('level 5: right type from another paragraph is wrong, and says '
      'where it belongs', () {
    var g = round(5).start();
    g = fillCurrent(g); // intro
    g = g.jumpTo(1).matchReason(0).state;
    final r = g.dropOnSlot('p2s0'); // Body 2's topic on Body 1's topic slot
    expect(r.ok, isFalse);
    expect(r.hint, contains('Body 2'));
  });

  test('level 5 pile holds this paragraph plus one later sentence, which '
      'counts as rightly left out once the paragraph is done', () {
    var g = round(5).start();
    final pile = g.pile;
    expect(pile.where((c) => c.paragraph == 0).length, 3);
    final later = pile.where((c) => c.paragraph > 0).toList();
    expect(later, hasLength(1));
    g = fillCurrent(g);
    expect(g.leftOut.map((c) => c.id), [later.single.id]);
    expect(round(1).start().leftOut, isEmpty);
  });

  test('level 6: distractors go in the bin, not on the page', () {
    var g = round(6).start();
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
    GameState start(EssayTemplate tp, {int level = 2}) => Round.build(
      template: tp,
      essay: essay,
      level: LevelSpec.of(level),
    ).start().dropOnSlot('p0s0', slot: 0).state;

    expect(start(tpl).dropOnSlot('p0s2').ok, isTrue);
    final r = start(ordered).dropOnSlot('p0s2');
    expect(r.ok, isFalse);
    expect(r.hint, 'First things first.');

    // Level 1: a card's box is its own, even among twins.
    expect(start(tpl, level: 1).targetSlot('p0s2'), 2);
    expect(start(tpl, level: 1).dropOnSlot('p0s2', slot: 1).ok, isFalse);
    expect(start(tpl, level: 1).dropOnSlot('p0s2', slot: 2).ok, isTrue);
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

  test('progress from before the Conclusion level moves levels 4–5 up', () {
    final old = Progress.fromJson({
      'stars': {
        'libraries': {'1': 3, '3': 2, '4': 3, '5': 1},
      },
    });
    expect(old.starsFor('libraries', 3), 2);
    expect(old.starsFor('libraries', 4), isNull);
    expect(old.starsFor('libraries', 5), 3);
    expect(old.starsFor('libraries', 6), 1);
    final again = Progress.fromJson(old.toJson());
    expect(again.starsFor('libraries', 5), 3, reason: 'migrates only once');
  });

  test('a highlighter swipe marks a reason when it mostly covers it', () {
    const thesis =
        'Libraries matter because they give everyone free knowledge and a '
        'safe place to learn.';
    const reasons = [
      'they give everyone free knowledge',
      'a safe place to learn',
    ];
    final words = thesisWords(thesis);
    expect(reasonSpans(thesis, reasons), [(3, 7), (9, 13)]);
    expect(reasonMarked(thesis, reasons, 3, 7), 0);
    expect(reasonMarked(thesis, reasons, 4, 8), 0, reason: 'a word off');
    expect(reasonMarked(thesis, reasons, 13, 9), 1, reason: 'backwards');
    expect(reasonMarked(thesis, reasons, 0, 2), isNull);
    expect(reasonMarked(thesis, reasons, 0, words.length - 1), isNull);
  });

  test('level 3: a body paragraph is done only once its reason matches', () {
    var g = round(3).start();
    expect(round(3).reasonFor(1), 0);
    expect(round(3).reasonFor(2), 1);
    expect(round(4).reasonFor(3), isNull);
    expect(round(1).marksReasonsAfter(0), isFalse);
    expect(round(2).marksReasonsAfter(0), isTrue);
    // The creature comes first: no box glows, and a sentence dropped now
    // goes back, with no mistake counted.
    expect(g.glowSlot(1), isNull);
    expect(g.nextSlotHint, GameState.reasonHint);
    final early = g.dropOnSlot('p1s0');
    expect(early.ok, isFalse);
    expect(early.state.wrongDrops, 0);
    final wrong = g.matchReason(1);
    expect(wrong.ok, isFalse);
    expect(wrong.hint, contains('Body 2'));
    final right = wrong.state.matchReason(0);
    expect(right.ok, isTrue);
    expect(right.paragraphDone, isFalse);
    g = right.state;
    expect(g.glowSlot(1), 0);
    g = fillCurrent(g);
    expect(g.isParagraphDone(1), isTrue);
  });

  test('creatures are saved per essay and default to the first ones', () {
    var p = const Progress();
    expect(p.creaturesFor('libraries', 2), kCreatures.take(2));
    p = p.withCreatures('libraries', ['🦖', '🐧']);
    final back = Progress.fromJson(p.record('libraries', 1, 3).toJson());
    expect(back.creaturesFor('libraries', 2), ['🦖', '🐧']);
    expect(back.starsFor('libraries', 1), 3);
  });
}
