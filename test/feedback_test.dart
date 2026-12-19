import 'dart:convert';

import 'package:essay_app/feedback/activity_log.dart';
import 'package:essay_app/feedback/feedback_layer.dart';
import 'package:essay_app/services/store.dart';
import 'package:essay_app/services/store_memory.dart';
import 'package:essay_app/state/providers.dart';
import 'package:essay_app/ui/play/play_screen.dart';
import 'package:essay_app/ui/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'play_screen_test.dart' show dragTo, settle, unmount;
import 'support.dart';

void main() {
  testWidgets('a two-finger hold saves a note with the screen and the '
      'last action', (tester) async {
    tester.view.physicalSize = const Size(1194, 834);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = MemoryStore();
    final container = ProviderContainer(
      overrides: [
        storeProvider.overrideWithValue(store as Store),
        contentProvider.overrideWith((ref) async => loadContentFromDisk()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(contentProvider.future);
    final nav = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildTheme(),
          navigatorKey: nav,
          navigatorObservers: [ActivityObserver(activityLog)],
          builder: (context, child) => FeedbackLayer(
            navigatorKey: nav,
            screenshots: false,
            child: child!,
          ),
          home: const PlayScreen(
            roundKey: (profileId: 'kid', essayId: 'libraries', level: 1),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // A wrong drop becomes the last action.
    await dragTo(
      tester,
      find.byKey(const ValueKey('card_p0s2')),
      find.byKey(const ValueKey('slot_0')),
    );
    expect(activityLog.last!.text, contains('dropped p0s2'));
    expect(activityLog.last!.text, contains('wrong box'));

    // One finger held still does nothing.
    final one = await tester.startGesture(const Offset(600, 780));
    await tester.pump(const Duration(seconds: 1));
    await one.up();
    await tester.pump();
    expect(find.byKey(const ValueKey('feedback_text')), findsNothing);

    // Two fingers held still open the note.
    final a = await tester.startGesture(const Offset(560, 780), pointer: 7);
    final b = await tester.startGesture(const Offset(640, 780), pointer: 8);
    await tester.pump(kFeedbackHold + const Duration(milliseconds: 50));
    await a.up();
    await b.up();
    await settle(tester);
    expect(find.byKey(const ValueKey('feedback_text')), findsOneWidget);
    expect(find.textContaining('dropped p0s2'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('feedback_text')),
      'The hook hint is confusing',
    );
    await tester.tap(find.byKey(const ValueKey('feedback_save')));
    await settle(tester);

    final keys = store.data.keys.where((k) => k.startsWith('feedback.'));
    expect(keys, hasLength(1));
    final saved = jsonDecode(store.data[keys.single]!) as Map;
    expect(saved['text'], 'The hook hint is confusing');
    expect(saved['lastAction'], contains('wrong'));
    expect(saved['screenSize'], '1194x834');
    expect(find.byKey(const ValueKey('feedback_toast')), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await unmount(tester);
  });
}
