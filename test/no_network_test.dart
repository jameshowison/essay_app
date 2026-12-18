// The app never connects to the internet (TECH_GUIDE.md §3.4). Links the
// user taps would not count; native SDKs inside plugins are audited by hand.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the app carries no network client', () {
    final banned = RegExp(
      r'''package:(http|dio|web_socket_channel|grpc|socket_io_client)/'''
      r'''|\bHttpClient\b|\bWebSocket\b|\bHttpRequest\b|\bRawSocket\b|\bSocket\.connect\b''',
    );
    final hits = <String>[];
    for (final f in Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final code = lines[i].split('//').first; // comments may name them
        if (banned.hasMatch(code)) {
          hits.add('${f.path}:${i + 1}: ${lines[i].trim()}');
        }
      }
    }
    expect(hits, isEmpty);
  });

  test('no networking or telemetry package is a direct dependency', () {
    final deps = RegExp(
      r'^  (http|dio|web_socket_channel|grpc|socket_io_client|'
      r'firebase_[a-z_]+|sentry[a-z_]*|connectivity_plus):',
      multiLine: true,
    );
    final found = deps
        .allMatches(File('pubspec.yaml').readAsStringSync())
        .map((m) => m[1])
        .toList();
    expect(found, isEmpty);
  });
}
