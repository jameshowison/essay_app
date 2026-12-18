import 'package:essay_app/services/store.dart';
import 'package:essay_app/services/store_memory.dart';
import 'package:essay_app/state/play_controller.dart';
import 'package:essay_app/state/providers.dart';
import 'package:essay_app/ui/play/play_screen.dart';
import 'package:essay_app/ui/play/running_paragraph.dart';
import 'package:essay_app/ui/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

/// Drags [from] onto [to] with a real pointer, in steps, as a finger would.
Future<void> dragTo(WidgetTester tester, Finder from, Finder to) async {
  final g = await tester.startGesture(tester.getCenter(from));
  await tester.pump(const Duration(milliseconds: 50));
  final start = tester.getCenter(from);
  final end = tester.getCenter(to);
  for (var i = 1; i <= 10; i++) {
    await g.moveTo(Offset.lerp(start, end, i / 10)!);
    await tester.pump(const Duration(milliseconds: 16));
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

  testWidgets('level 1 at iPad size: a wrong drag bounces with a hint, '
      'right drags fill the intro, and level done happens on the paper', (
    tester,
  ) async {
    final c = await pumpPlay(tester, key);
    expect(find.byKey(const ValueKey('paper_title')), findsOneWidget);
    expect(find.text('0 of 3'), findsOneWidget);

    // Thesis onto the Hook slot: bounces back, hint, nothing placed.
    await dragTo(
      tester,
      find.byKey(const ValueKey('card_p0s2')),
      find.byKey(const ValueKey('slot_0')),
    );
    expect(find.byKey(const ValueKey('hint_text')), findsOneWidget);
    expect(find.textContaining('Thesis'), findsWidgets);
    expect(find.text('0 of 3'), findsOneWidget);
    expect(c.read(playProvider(key)).bouncedCardId, 'p0s2');

    for (var s = 0; s < 3; s++) {
      await dragTo(
        tester,
        find.byKey(ValueKey('card_p0s$s')),
        find.byKey(ValueKey('slot_$s')),
      );
    }
    expect(find.text('3 of 3'), findsOneWidget);
    // A right drop ends the bounce, so no card wiggles again later (memo 32).
    expect(c.read(playProvider(key)).bouncedCardId, isNull);

    // The last paragraph has no quick cheer: the level-done cheer replaces
    // the pile, next to the finished paper, with the star sentence.
    expect(find.byKey(const ValueKey('quick_cheer')), findsNothing);
    expect(find.byKey(const ValueKey('finished_paper')), findsOneWidget);
    expect(find.text('You built the intro!'), findsOneWidget);
    expect(find.byKey(const ValueKey('spotlight_0')), findsOneWidget);
    expect(find.textContaining('every body paragraph backs it up'), findsOne);
    expect(find.byKey(const ValueKey('level_done_actions')), findsOneWidget);
    expect(find.byKey(const ValueKey('hint')), findsNothing);

    // Finishing records stars for this child (one wrong drop: 2 stars).
    final progress = await c.read(progressProvider('kid').future);
    expect(progress.starsFor('libraries', 1), 2);
    expect(progress.isUnlocked('libraries', 2), isTrue);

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
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is RunningParagraph &&
            w.plainText.startsWith('Libraries matter because'),
      ),
      findsOneWidget,
    );
    final k = (profileId: 'kid', essayId: 'libraries', level: 3);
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

  testWidgets('lays out without overflow in a desktop window', (tester) async {
    await pumpPlay(tester, key, size: const Size(1440, 900));
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });
}
