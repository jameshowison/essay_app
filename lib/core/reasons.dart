/// The thesis's reasons (owner, 2026-12-18): a child swipes a highlighter
/// across the thesis to mark each reason. The check is forgiving about
/// where a swipe starts and ends.
library;

import 'model.dart';

/// The thesis split into words, as the marking step lays them out.
List<String> thesisWords(String thesis) =>
    thesis.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

/// Word ranges [start, end] (inclusive) of each reason in the thesis, or
/// null for a reason that isn't word for word in it.
List<(int, int)?> reasonSpans(String thesis, List<String> reasons) {
  final words = thesisWords(thesis);
  final starts = <int>[];
  var at = 0;
  for (final w in words) {
    at = thesis.indexOf(w, at);
    starts.add(at);
    at += w.length;
  }
  int wordAt(int char) {
    for (var i = words.length - 1; i >= 0; i--) {
      if (starts[i] <= char) return i;
    }
    return 0;
  }

  return [
    for (final r in reasons)
      switch (thesis.indexOf(r)) {
        < 0 => null,
        final c => (wordAt(c), wordAt(c + r.length - 1)),
      },
  ];
}

/// Which reason a swipe over words [a, b] marks, or null. It counts when
/// the swipe covers most of the reason (60%) and isn't mostly other words
/// (at least half of what it covers is the reason).
int? reasonMarked(String thesis, List<String> reasons, int a, int b) {
  final lo = a < b ? a : b;
  final hi = a < b ? b : a;
  final spans = reasonSpans(thesis, reasons);
  int? best;
  var bestScore = 0.0;
  for (final (k, span) in spans.indexed) {
    if (span == null) continue;
    final (s, e) = span;
    final overlap = (hi < e ? hi : e) - (lo > s ? lo : s) + 1;
    if (overlap <= 0) continue;
    final covers = overlap / (e - s + 1);
    final purity = overlap / (hi - lo + 1);
    if (covers >= 0.6 && purity >= 0.5 && covers + purity > bestScore) {
      best = k;
      bestScore = covers + purity;
    }
  }
  return best;
}

/// Problems with an essay's reasons, in plain words (for the validator).
List<String> validateReasons(Essay e, EssayTemplate t) {
  if (e.reasons.isEmpty) return const [];
  final spot = t.thesisSpot;
  if (spot == null) {
    return ['“${e.title}” lists reasons, but its template has no thesis.'];
  }
  if (spot.paragraph >= e.paragraphs.length ||
      spot.slot >= e.paragraphs[spot.paragraph].length) {
    return const []; // the shape check reports this
  }
  final thesis = e.paragraphs[spot.paragraph][spot.slot].text;
  final problems = <String>[];
  final bodies = t.paragraphs.where((p) => p.family == Family.body).length;
  if (e.reasons.length != bodies) {
    problems.add(
      '“${e.title}” lists ${e.reasons.length} reasons for $bodies body '
      'paragraphs.',
    );
  }
  var last = -1;
  for (final r in e.reasons) {
    final at = thesis.indexOf(r);
    if (at < 0) {
      problems.add(
        '“${e.title}”: the reason “$r” isn’t word for word in '
        'the thesis.',
      );
    } else if (at < last) {
      problems.add(
        '“${e.title}”: list the reasons in the order the thesis '
        'gives them.',
      );
    }
    last = at;
  }
  return problems;
}
