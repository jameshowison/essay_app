/// A short, in-memory trail of what the player just did, so tester
/// feedback can say "the last action" without the tester describing it.
///
/// Only the last [ActivityLog.capacity] entries are kept. Nothing is stored
/// until a tester saves feedback.
library;

import 'package:flutter/widgets.dart';

class ActivityEntry {
  const ActivityEntry(this.at, this.text);
  final DateTime at;
  final String text;

  Map<String, Object?> toJson() => {'at': at.toIso8601String(), 'text': text};

  @override
  String toString() => text;
}

class ActivityLog {
  ActivityLog({this.capacity = 30});

  final int capacity;
  final List<ActivityEntry> _entries = [];

  /// The name of the top route, as set in its [RouteSettings].
  String screen = 'start';

  List<ActivityEntry> get entries => List.unmodifiable(_entries);

  ActivityEntry? get last => _entries.isEmpty ? null : _entries.last;

  void add(String text) {
    _entries.add(ActivityEntry(DateTime.now(), text));
    if (_entries.length > capacity) _entries.removeAt(0);
  }
}

/// The app's one log. A plain global, so the navigator observer and the
/// play controller can write to it without a widget context.
final activityLog = ActivityLog();

/// Records screen changes. Routes are named with [RouteSettings.name].
class ActivityObserver extends NavigatorObserver {
  ActivityObserver(this.log);
  final ActivityLog log;

  String _name(Route<dynamic>? r) => switch (r?.settings.name) {
    '/' => 'profiles',
    final String n => n,
    null => r?.runtimeType.toString() ?? '?',
  };

  void _now(Route<dynamic>? top, String verb) {
    // Dialogs and sheets are popup routes; they don't change the screen.
    if (top is PopupRoute) return;
    log.screen = _name(top);
    log.add('$verb ${log.screen}');
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _now(route, 'opened');

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _now(newRoute, 'opened');

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PopupRoute) return;
    _now(previousRoute, 'back to');
  }
}
