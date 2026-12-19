import 'package:essay_app/services/store.dart';
import 'package:essay_app/services/store_memory.dart';
import 'package:essay_app/state/play_controller.dart';
import 'package:essay_app/state/providers.dart';
import 'package:essay_app/ui/play/play_screen.dart';
import 'package:essay_app/ui/theme/app_theme.dart';
import 'package:essay_app/ui/widgets/dashed_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

/// Drags [from] onto [to] with a real pointer, in steps, as a finger would,
/// and holds it there for [hold].
Future<void> dragTo(
  WidgetTester tester,
  Finder from,
  Finder to, {
  Duration hold = Duration.zero,
}) async {
  final g = await tester.startGesture(tester.getCenter(from));
  await tester.pump(const Duration(milliseconds: 50));
  final start = tester.getCenter(from);
  final end = tester.getCenter(to);
  for (var i = 1; i <= 10; i++) {
    await g.moveTo(Offset.lerp(start, end, i / 10)!);
    await tester.pump(const Duration(milliseconds: 16));
  }
  for (
    var t = Duration.zero;
    t < hold;
    t += const Duration(milliseconds: 100)
  ) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await g.up();
  await settle(tester);
}

/// Pumps a second of frames. pumpAndSettle never returns once the cheer's
/// looping animation is on screen.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Unmounts the app and lets pending timers (Riverpod disposal) run.
Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

Future<ProviderContainer> pumpPlay(
  WidgetTester tester,
  RoundKey key, {
  Size size = const Size(1194, 834),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final lib = loadContentFromDisk();
  final container = ProviderContainer(
    overrides: [
      storeProvider.overrideWithValue(MemoryStore() as Store),
      contentProvider.overrideWith((ref) async => lib),
    ],
  );
  addTearDown(container.dispose);
  await container.read(contentProvider.future);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildTheme(),
        home: PlayScreen(roundKey: key),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  const key = (profileId: 'kid', essayId: 'libraries', level: 1);

  testWidgets('level 1 at iPad size: a drag to another box just goes back, '
      'the boxes fill in any order, and level done happens on the paper', (
    tester,
  ) async {
    final c = await pumpPlay(tester, key);
    expect(find.byKey(const ValueKey('paper_title')), findsOneWidget);
    expect(find.text('0 of 3'), findsOneWidget);

    // Thesis onto the Hook box: it goes back, with no hint and no mistake.
    await dragTo(
      tester,
      find.byKey(const ValueKey('card_p0s2')),
      find.byKey(const ValueKey('slot_0')),
    );
    expect(find.byKey(const ValueKey('hint_text')), findsNothing);
    expect(find.text('0 of 3'), findsOneWidget);
    expect(c.read(playProvider(key)).bouncedCardId, isNull);
    expect(c.read(playProvider(key)).game.wrongDrops, 0);

    for (final s in [2, 0, 1]) {
      await dragTo(
        tester,
        find.byKey(ValueKey('card_p0s$s')),
        find.byKey(ValueKey('slot_$s')),
      );
    }
    expect(find.text('3 of 3'), findsOneWidget);

    // The last paragraph has no quick cheer: the level-done cheer replaces
    // the pile, next to the finished paper, with the star sentence.
    expect(find.byKey(const ValueKey('quick_cheer')), findsNothing);
    expect(find.byKey(const ValueKey('finished_paper')), findsOneWidget);
    expect(find.text('You built the intro!'), findsOneWidget);
    expect(find.byKey(const ValueKey('spotlight_0')), findsOneWidget);
    expect(find.textContaining('every body paragraph backs it up'), findsOne);
    expect(find.byKey(const ValueKey('level_done_actions')), findsOneWidget);
    expect(find.byKey(const ValueKey('hint')), findsNothing);

    // Finishing records stars for this child (no mistakes: 3 stars).
    final progress = await c.read(progressProvider('kid').future);
    expect(progress.starsFor('libraries', 1), 3);
    expect(progress.isUnlocked('libraries', 2), isTrue);

    // Undo works from level done too: the last sentence goes back to the
    // pile, and the stars already earned stay.
    await tester.tap(find.byKey(const ValueKey('undo')));
    await settle(tester);
    expect(find.byKey(const ValueKey('finished_paper')), findsNothing);
    expect(find.text('2 of 3'), findsOneWidget);
    expect(find.byKey(const ValueKey('card_p0s1')), findsOneWidget);
    expect(
      (await c.read(progressProvider('kid').future)).starsFor('libraries', 1),
      3,
    );
    await dragTo(
      tester,
      find.byKey(const ValueKey('card_p0s1')),
      find.byKey(const ValueKey('slot_1')),
    );
    expect(find.byKey(const ValueKey('finished_paper')), findsOneWidget);

    // Play again starts the same round over.
    await tester.tap(find.byKey(const ValueKey('play_again')));
    await settle(tester);
    expect(find.text('0 of 3'), findsOneWidget);
    expect(find.byKey(const ValueKey('finished_paper')), findsNothing);
    await unmount(tester);
  });

  testWidgets('level 3: the thesis is pinned above Body 1, and its cheer '
      'spotlights the topic sentence', (tester) async {
    final c = await pumpPlay(tester, (
      profileId: 'kid',
      essayId: 'libraries',
      level: 3,
    ));
    expect(find.byKey(const ValueKey('thesis_strip')), findsOneWidget);
    // The thesis, with its reasons' creatures ready to drag.
    expect(find.byKey(const ValueKey('thesis_reasons')), findsOneWidget);
    expect(find.textContaining('Libraries matter because'), findsOneWidget);
    expect(find.byKey(const ValueKey('creature_token_0')), findsOneWidget);
    final k = (profileId: 'kid', essayId: 'libraries', level: 3);
    // The creature comes first: the well and its prompt, and no box glows
    // yet, so the child knows which topic sentence to look for.
    expect(find.byKey(const ValueKey('reason_well')), findsOneWidget);
    expect(find.byKey(const ValueKey('reason_prompt')), findsOneWidget);
    expect(c.read(playProvider(k)).game.glowSlot(1), isNull);
    await dragTo(
      tester,
      find.byKey(const ValueKey('creature_token_1')),
      find.byKey(const ValueKey('reason_well')),
    );
    expect(find.textContaining('goes with Body 2'), findsOneWidget);
    await dragTo(
      tester,
      find.byKey(const ValueKey('creature_token_0')),
      find.byKey(const ValueKey('reason_well')),
    );
    expect(
      find.text('Now find the topic sentence about that reason.'),
      findsOne,
    );
    for (var s = 0; s < 4; s++) {
      await dragTo(
        tester,
        find.byKey(ValueKey('card_p1s$s')),
        find.byKey(ValueKey('slot_$s')),
      );
    }
    expect(c.read(playProvider(k)).cheerFor, 1);
    expect(find.byKey(const ValueKey('quick_cheer')), findsOneWidget);

    expect(find.byKey(const ValueKey('spotlight_1')), findsOneWidget);
    expect(find.text('Star sentence: Topic sentence'), findsOneWidget);

    // On to Body 2: reason 1's creature is used up, grey and fixed; only
    // reason 2's can be dragged.
    await tester.tap(find.byKey(const ValueKey('cheer_continue')));
    await settle(tester);
    expect(find.byKey(const ValueKey('creature_used_0')), findsOneWidget);
    // …and sits on Body 1's tile in the essay map.
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('map_body1')),
        matching: find.byKey(const ValueKey('map_creature')),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('map_creature')), findsOneWidget);
    expect(find.byKey(const ValueKey('creature_token_0')), findsNothing);
    expect(find.byKey(const ValueKey('creature_token_1')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('back')));
    await settle(tester);
    await unmount(tester);
  });

  testWidgets('level 5: a later sentence left in the pile is cheered', (
    tester,
  ) async {
    final k = (profileId: 'kid', essayId: 'libraries', level: 5);
    final c = await pumpPlay(tester, k);
    final later = c
        .read(playProvider(k))
        .game
        .pile
        .where((x) => x.paragraph > 0)
        .single;
    for (var s = 0; s < 3; s++) {
      await dragTo(
        tester,
        find.byKey(ValueKey('card_p0s$s')),
        find.byKey(ValueKey('slot_$s')),
      );
    }
    // The intro holds the thesis: mark its reasons first ("Show me" marks
    // the next one), pick creatures, then the cheer.
    expect(find.byKey(const ValueKey('reasons_step')), findsOneWidget);
    expect(find.byKey(const ValueKey('quick_cheer')), findsNothing);
    for (var r = 0; r < 2; r++) {
      await tester.tap(find.byKey(const ValueKey('reasons_show')));
      await settle(tester);
      await tester.tap(find.byKey(ValueKey('creature_${r + 2}')));
      await settle(tester);
    }
    await tester.tap(find.byKey(const ValueKey('reasons_done')));
    await settle(tester);
    expect(c.read(playProvider(k)).creatures, ['🦋', '🐌']);
    final saved = await c.read(progressProvider('kid').future);
    expect(saved.creaturesFor('libraries', 2), ['🦋', '🐌']);
    // The cheer's star sentence, the thesis, now wears those creatures.
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('quick_cheer')),
        matching: find.byKey(const ValueKey('thesis_with_creatures')),
      ),
      findsOneWidget,
    );
    expect(find.byKey(ValueKey('left_out_${later.id}')), findsOneWidget);
    expect(find.text('You didn’t fall for it!'), findsOneWidget);
    expect(find.byKey(const ValueKey('thesis_strip')), findsNothing);
    await unmount(tester);
  });

  testWidgets('level 6 shows the Doesn’t belong bin; level 5 doesn’t', (
    tester,
  ) async {
    await pumpPlay(tester, (profileId: 'k', essayId: 'libraries', level: 6));
    expect(find.byKey(const ValueKey('bin')), findsOneWidget);
    await unmount(tester);
    await pumpPlay(tester, (profileId: 'k', essayId: 'libraries', level: 5));
    expect(find.byKey(const ValueKey('bin')), findsNothing);
    await unmount(tester);
  });

  testWidgets('level 1: the cards wear their colors, the boxes are grey, '
      'and a carried card\'s box fills with its color', (tester) async {
    final c = await pumpPlay(tester, key);
    final colors = TypeColors.of(c.read(playProvider(key)).game.template);
    DashedBox box(int s) => tester.widget<DashedBox>(
      find.descendant(
        of: find.byKey(ValueKey('slot_$s')),
        matching: find.byType(DashedBox),
      ),
    );
    final card = find.byKey(const ValueKey('card_p0s0'));
    final cardFill =
        (tester
                    .widget<Container>(
                      find
                          .descendant(
                            of: card,
                            matching: find.byType(Container),
                          )
                          .first,
                    )
                    .decoration!
                as BoxDecoration)
            .color;
    expect(cardFill, colors['hook'].fill);
    for (final s in [0, 1, 2]) {
      expect(box(s).fill, TypeShade.hidden.pale);
      expect(box(s).glow, isNull);
    }

    final g = await tester.startGesture(tester.getCenter(card));
    await g.moveBy(const Offset(-80, 0));
    await tester.pump();
    await g.moveBy(const Offset(-80, 0));
    // Grey, with no glow, for 2.5 s, so the child reads the boxes first.
    await tester.pump(const Duration(milliseconds: 2400));
    expect(box(0).fill, TypeShade.hidden.pale);
    expect(box(0).glow, isNull);
    await tester.pump(const Duration(milliseconds: 400));
    expect(box(0).fill, isNot(TypeShade.hidden.pale));
    expect(box(0).fill, isNot(colors['hook'].pale));
    expect(box(0).glow, isNotNull);
    await tester.pump(const Duration(milliseconds: 2000));
    expect(box(0).fill, colors['hook'].pale);
    expect(box(0).glow, colors['hook'].glow);
    expect(box(1).fill, TypeShade.hidden.pale);
    expect(box(2).glow, isNull);

    // Let go away from the boxes: the card goes back, the box turns grey.
    await g.up();
    await settle(tester);
    expect(box(0).fill, TypeShade.hidden.pale);
    expect(find.text('0 of 3'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('lays out without overflow in a desktop window', (tester) async {
    await pumpPlay(tester, key, size: const Size(1440, 900));
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });

  testWidgets('a wrong drag bounces with a hint; Undo puts the last placed '
      'sentence back in the pile and keeps the mistakes', (tester) async {
    const key = (profileId: 'kid', essayId: 'libraries', level: 2);
    final c = await pumpPlay(tester, key);
    expect(
      tester.widget<OutlinedButton>(find.byKey(const ValueKey('undo'))).enabled,
      isFalse,
    );
    await dragTo(
      tester,
      find.byKey(const ValueKey('card_p0s1')),
      find.byKey(const ValueKey('slot_0')),
    ); // wrong: bounces back, with the type's job as a hint
    expect(find.byKey(const ValueKey('hint_text')), findsOneWidget);
    expect(find.textContaining('Background'), findsWidgets);
    expect(c.read(playProvider(key)).bouncedCardId, 'p0s1');
    await dragTo(
      tester,
      find.byKey(const ValueKey('card_p0s0')),
      find.byKey(const ValueKey('slot_0')),
    );
    expect(find.text('1 of 3'), findsOneWidget);
    // A right drop ends the bounce, so no card wiggles again later (memo 32).
    expect(c.read(playProvider(key)).bouncedCardId, isNull);
    await tester.tap(find.byKey(const ValueKey('undo')));
    await settle(tester);
    expect(find.text('0 of 3'), findsOneWidget);
    expect(find.byKey(const ValueKey('card_p0s0')), findsOneWidget);
    expect(c.read(playProvider(key)).game.wrongDrops, 1);
    await unmount(tester);
  });

  testWidgets('ordered repeats are numbered, with a then-arrow', (
    tester,
  ) async {
    await pumpPlay(tester, (profileId: 'kid', essayId: 'biscuit', level: 1));
    expect(find.textContaining('Background 1'), findsWidgets);
    expect(find.textContaining('Background 2'), findsWidgets);
    expect(find.byKey(const ValueKey('then_2')), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('the conclusion pins the hook and the thesis', (tester) async {
    await pumpPlay(tester, (profileId: 'kid', essayId: 'libraries', level: 4));
    expect(find.byKey(const ValueKey('recall_hook')), findsOneWidget);
    expect(find.byKey(const ValueKey('recall_thesis')), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('the conclusion fills the closing thought first, then the '
      'restated thesis', (tester) async {
    const k4 = (profileId: 'kid', essayId: 'libraries', level: 4);
    final c = await pumpPlay(tester, k4);
    expect(find.textContaining('Find the closing thought first'), findsOne);
    expect(c.read(playProvider(k4)).game.nextSlot(3), 2);
    // The restated thesis is not wanted yet: it bounces.
    await dragTo(
      tester,
      find.byKey(const ValueKey('card_p3s0')),
      find.byKey(const ValueKey('slot_2')),
    );
    expect(c.read(playProvider(k4)).bouncedCardId, 'p3s0');
    // With the closing placed, the paper reads in essay order: the boxes
    // for sentences 1 and 2 come before it.
    await dragTo(
      tester,
      find.byKey(const ValueKey('card_p3s2')),
      find.byKey(const ValueKey('slot_2')),
    );
    final closing = find.byKey(const ValueKey('paper_text_2'));
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('slot_0'))).dy,
      lessThan(tester.getTopLeft(closing.first).dy),
    );
    for (final s in [0, 1]) {
      await dragTo(
        tester,
        find.byKey(ValueKey('card_p3s$s')),
        find.byKey(ValueKey('slot_$s')),
      );
    }
    final game = c.read(playProvider(k4)).game;
    expect(c.read(playProvider(k4)).finished, isTrue);
    // The finished paragraph reads in essay order.
    expect(
      [for (final (_, card) in game.placedBySlot(3)) card.id],
      ['p3s0', 'p3s1', 'p3s2'],
    );
    await unmount(tester);
  });
}
