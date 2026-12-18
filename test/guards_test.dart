// Design invariants written as tests (TECH_GUIDE.md §3.3, §3.5).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Iterable<File> _dartFiles(String dir) => Directory(dir)
    .listSync(recursive: true)
    .whereType<File>()
    .where((f) => f.path.endsWith('.dart'));

void main() {
  test('color literals live only in the theme and palette', () {
    // Color means sentence type and nothing else, so every color comes
    // from lib/ui/theme/ (neutrals and TypeColors) or lib/core/palette.dart.
    final allowed = {'lib/ui/theme/', 'lib/core/palette.dart', 'lib/debug/'};
    final literal = RegExp(
      r'\bColor\(0x|\bColor\.fromARGB|\bColors\.(?!transparent\b)',
    );
    final hits = <String>[];
    for (final f in _dartFiles('lib')) {
      if (allowed.any(f.path.startsWith)) continue;
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final code = lines[i].split('//').first;
        if (literal.hasMatch(code)) {
          hits.add('${f.path}:${i + 1}: ${lines[i].trim()}');
        }
      }
    }
    expect(hits, isEmpty);
  });

  test('lib/core is pure Dart (no Flutter, no dart:io)', () {
    final hits = <String>[
      for (final f in _dartFiles('lib/core'))
        for (final l in f.readAsLinesSync())
          if (l.startsWith('import') &&
              (l.contains('package:flutter') ||
                  l.contains('dart:io') ||
                  l.contains('dart:ui')))
            '${f.path}: $l',
    ];
    expect(hits, isEmpty);
  });

  test('no platform checks outside lib/ui/adaptive and the store façade', () {
    final banned = RegExp(r'\bkIsWeb\b|\bPlatform\.is|defaultTargetPlatform');
    final hits = <String>[];
    for (final f in _dartFiles('lib')) {
      if (f.path.startsWith('lib/ui/adaptive/') ||
          f.path.endsWith('_io.dart') ||
          f.path.endsWith('_web.dart')) {
        continue;
      }
      final text = f
          .readAsLinesSync()
          .map((l) => l.split('//').first)
          .join('\n');
      if (banned.hasMatch(text)) hits.add(f.path);
    }
    expect(hits, isEmpty);
  });

  test('every file under assets/ is in assets/catalog.json, and back', () {
    final catalog =
        (jsonDecode(File('assets/catalog.json').readAsStringSync())
                as Map<String, Object?>)['files']
            as Map<String, Object?>;
    final onDisk = {
      for (final f in Directory(
        'assets',
      ).listSync(recursive: true).whereType<File>())
        f.path,
    }..removeAll({'assets/catalog.json'});
    onDisk.removeWhere((p) => p.endsWith('.DS_Store'));
    expect(
      onDisk.difference(catalog.keys.toSet()),
      isEmpty,
      reason: 'not in the catalog',
    );
    expect(
      catalog.keys.toSet().difference(onDisk),
      isEmpty,
      reason: 'catalog lists missing files',
    );
    for (final e in catalog.entries) {
      final m = e.value as Map<String, Object?>;
      expect(m['source'], isNotNull, reason: e.key);
      expect(m['licence'], isNotNull, reason: e.key);
    }
  });
}
