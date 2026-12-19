/// Checks content before it is played or saved, and lists problems in plain
/// words a grown-up (or an AI agent) can act on (DESIGN.md §8).
library;

import 'model.dart';
import 'reasons.dart';

List<String> validateLibrary(ContentLibrary lib) {
  final problems = <String>[];
  final templateIds = <String>{};
  for (final t in lib.templates) {
    if (!templateIds.add(t.id)) problems.add('Two templates use id “${t.id}”.');
    problems.addAll(validateTemplate(t));
  }
  final essayIds = <String>{};
  for (final e in lib.essays) {
    if (!essayIds.add(e.id)) problems.add('Two essays use id “${e.id}”.');
    final t = lib.templates.where((t) => t.id == e.templateId).firstOrNull;
    if (t == null) {
      problems.add(
        '“${e.title}” uses template “${e.templateId}”, '
        'which doesn’t exist.',
      );
      continue;
    }
    problems.addAll(validateEssay(e, t));
  }
  return problems;
}

List<String> validateTemplate(EssayTemplate t) {
  final problems = <String>[];
  final typeIds = <String>{};
  for (final ty in t.types) {
    if (!typeIds.add(ty.id)) {
      problems.add(
        'Template “${t.name}”: two sentence types use id “${ty.id}”.',
      );
    }
  }
  if (t.paragraphs.isEmpty) {
    problems.add('Template “${t.name}” has no paragraphs.');
  }
  for (final p in t.paragraphs) {
    if (p.slots.isEmpty) {
      problems.add('Template “${t.name}”, ${p.name}: no slots.');
    }
    for (final s in p.slots) {
      if (!typeIds.contains(s)) {
        problems.add(
          'Template “${t.name}”, ${p.name}: slot type “$s” '
          'isn’t one of its sentence types.',
        );
      }
    }
    if (p.orderMatters && (p.orderReason ?? '').trim().isEmpty) {
      problems.add(
        'Template “${t.name}”, ${p.name}: order matters, so it '
        'needs a reason (shown as the hint).',
      );
    }
    if (p.spotlight != null && p.spotlightSlot == null) {
      problems.add(
        'Template “${t.name}”, ${p.name}: the spotlight “${p.spotlight}” '
        'isn’t one of its slots.',
      );
    }
    final fo = p.fillOrder;
    if (fo != null &&
        (fo.length != p.slots.length ||
            fo.toSet().length != fo.length ||
            fo.any((i) => i < 0 || i >= p.slots.length))) {
      problems.add(
        'Template “${t.name}”, ${p.name}: the fill order must list each '
        'slot once.',
      );
    }
    for (final r in p.recall) {
      if (t.recallSpot(t.paragraphs.indexOf(p), r) == null) {
        problems.add(
          'Template “${t.name}”, ${p.name}: it recalls “$r”, but no earlier '
          'paragraph has that type.',
        );
      }
    }
    if (p.spotlight != null && (p.spotlightWhy ?? '').trim().isEmpty) {
      problems.add(
        'Template “${t.name}”, ${p.name}: the spotlight needs a “why” line.',
      );
    }
  }
  return problems;
}

List<String> validateEssay(Essay e, EssayTemplate t) {
  final problems = <String>[...validateReasons(e, t)];
  if (e.paragraphs.length != t.paragraphs.length) {
    problems.add(
      '“${e.title}” has ${e.paragraphs.length} paragraphs; '
      'template “${t.name}” has ${t.paragraphs.length}.',
    );
  }
  for (var p = 0; p < t.paragraphs.length && p < e.paragraphs.length; p++) {
    final spec = t.paragraphs[p];
    final got = e.paragraphs[p];
    if (got.length != spec.slots.length) {
      problems.add(
        '“${e.title}”, ${spec.name}: ${got.length} sentences '
        'for ${spec.slots.length} slots.',
      );
    }
    for (var s = 0; s < got.length; s++) {
      final sentence = got[s];
      final where = s < spec.slots.length
          ? '${spec.name}, ${t.types.where((x) => x.id == spec.slots[s]).firstOrNull?.name ?? spec.slots[s]}'
          : '${spec.name}, sentence ${s + 1}';
      if (sentence.text.trim().isEmpty) {
        problems.add('“${e.title}”, $where: the sentence is empty.');
      }
      final tip = sentence.tip;
      if (tip != null && !sentence.text.startsWith(tip)) {
        problems.add(
          '“${e.title}”, $where: the tip “$tip” must be exactly '
          'how the sentence starts.',
        );
      }
    }
  }
  return problems;
}
