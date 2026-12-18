import 'package:essay_app/services/store.dart';
import 'package:essay_app/services/store_memory.dart';
import 'package:essay_app/state/play_controller.dart';
import 'package:essay_app/state/providers.dart';
import 'package:essay_app/ui/play/play_screen.dart';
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
      'right drags fill the intro and cheer', (tester) async {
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
    expect(find.byKey(const ValueKey('quick_cheer')), findsOneWidget);
    expect(find.text('Intro done!'), findsOneWidget);

    // Finishing records stars for this child (one wrong drop: 2 stars).
    await tester.tap(find.byKey(const ValueKey('cheer_continue')));
    await settle(tester);
    expect(find.byKey(const ValueKey('level_done_title')), findsOneWidget);
    final progress = await c.read(progressProvider('kid').future);
    expect(progress.starsFor('libraries', 1), 2);
    expect(progress.isUnlocked('libraries', 2), isTrue);
    await unmount(tester);
  });

  testWidgets('level 5 shows the Doesn’t belong bin; level 4 doesn’t', (
    tester,
  ) async {
    await pumpPlay(tester, (profileId: 'k', essayId: 'libraries', level: 5));
    expect(find.byKey(const ValueKey('bin')), findsOneWidget);
    await unmount(tester);
    await pumpPlay(tester, (profileId: 'k', essayId: 'libraries', level: 4));
    expect(find.byKey(const ValueKey('bin')), findsNothing);
    await unmount(tester);
  });

  testWidgets('lays out without overflow in a desktop window', (tester) async {
    await pumpPlay(tester, key, size: const Size(1440, 900));
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });
}
