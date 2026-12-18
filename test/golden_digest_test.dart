// Golden-digest safety net (TECH_GUIDE.md §6.4): every essay × level ->
// the generated pile, slots and strip, digested into one JSON snapshot. A
// refactor must leave it unchanged; a deliberate change refreshes it:
//
//   UPDATE_SNAPSHOT=1 flutter test test/golden_digest_test.dart
import 'dart:convert';
import 'dart:io';

import 'package:essay_app/core/game.dart';
import 'package:essay_app/core/levels.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

const _goldenPath = 'test/fixtures/golden_digests.json';

/// 64-bit FNV-1a over UTF-8, as hex.
String digest(String s) {
  var h = 0xcbf29ce484222325;
  for (final b in utf8.encode(s)) {
    h ^= b;
    h *= 0x100000001b3;
  }
  String hex32(int v) => (v & 0xFFFFFFFF).toRadixString(16).padLeft(8, '0');
  return hex32(h >>> 32) + hex32(h);
}

void main() {
  test('round set-up is unchanged for every essay × level', () {
    final lib = loadContentFromDisk();
    final now = <String, String>{};
    for (final e in lib.essays) {
      final siblings = lib.siblings(e);
      for (final level in LevelSpec.all) {
        final round = Round.build(
          template: lib.template(e.templateId),
          essay: e,
          level: level,
          distractorSource: siblings.isEmpty ? null : siblings.first,
        );
        final g = round.start();
        final text = [
          'scope ${round.scope}',
          'cards ${round.cards.map((c) => '${c.id}:${c.typeId}:${c.sentence.text}').join('|')}',
          'pile ${g.pile.map((c) => c.id).join(',')}',
          'slots ${g.currentSpec.slots.join(',')}',
          'coach ${level.coachLine(e)}',
        ].join('\n');
        now['${e.id}/L${level.number}'] = digest(text);
      }
    }
    final file = File(_goldenPath);
    if (Platform.environment['UPDATE_SNAPSHOT'] == '1' || !file.existsSync()) {
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert(now)}\n',
      );
    }
    final golden = (jsonDecode(file.readAsStringSync()) as Map)
        .cast<String, String>();
    expect(now, golden);
  });
}
