import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marionette_flutter/marionette_flutter.dart';

import 'build_info.dart';
import 'debug/debug_extensions.dart';
import 'debug/dev_viewport.dart';
import 'debug/reset_ui.dart';
import 'feedback/activity_log.dart';
import 'feedback/feedback_layer.dart';
import 'ui/profiles/profile_picker.dart';
import 'ui/theme/app_theme.dart';

Future<void> main() async {
  if (kDebugMode) {
    MarionetteBinding.ensureInitialized(); // must be the FIRST binding created
  } else {
    WidgetsFlutterBinding.ensureInitialized();
  }
  debugPrint('build $kBuildRef');
  final container = ProviderContainer();
  if (kDebugMode) registerDebugExtensions(container);
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const DevViewport(child: GrowYourEssayApp()),
    ),
  );
}

class GrowYourEssayApp extends StatelessWidget {
  const GrowYourEssayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Grow Your Essay',
      debugShowCheckedModeBanner: false,
      navigatorKey: appNavigatorKey,
      navigatorObservers: [ActivityObserver(activityLog)],
      builder: kFeedbackEnabled
          ? (context, child) => FeedbackLayer(
              navigatorKey: appNavigatorKey,
              child: child ?? const SizedBox.shrink(),
            )
          : null,
      theme: buildTheme(),
      home: const ProfilePicker(),
    );
  }
}
