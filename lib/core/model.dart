/// Templates and essays: the structure of an essay is data, not code
/// (DESIGN.md §7).
///
/// Pure Dart: nothing in `lib/core/` imports Flutter (TECH_GUIDE.md §3.2).
library;

/// A sentence type's family. It drives color: intro types are warm, body
/// types cool, conclusion types purple.
enum Family { intro, body, conclusion }

Family _family(Object? v) => Family.values.byName(v as String);

/// A kind of sentence, such as Topic or Detail.
class SentenceType {
  const SentenceType({
    required this.id,
    required this.name,
    required this.job,
    required this.family,
    this.treePart,
  });

  final String id;
  final String name;

  /// Which part of the poster's tree this type is (roots, trunk, ...).
  /// Kept for the parked "see it grow" reward; unused for now.
  final String? treePart;

  /// Short job line, e.g. "a fact or example". Shown after the name in
  /// empty slots and used to build the default hint.
  final String job;
  final Family family;

  factory SentenceType.fromJson(Map<String, Object?> j) => SentenceType(
    id: j['id'] as String,
    name: j['name'] as String,
    job: j['job'] as String,
    family: _family(j['family']),
    treePart: j['treePart'] as String?,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'job': job,
    'family': family.name,
    if (treePart != null) 'treePart': treePart,
  };
}

/// One paragraph of a template: its name, family and ordered slots.
class ParagraphSpec {
  const ParagraphSpec({
    required this.id,
    required this.name,
    required this.family,
    required this.slots,
    this.orderMatters = false,
    this.orderReason,
    this.spotlight,
    this.spotlightWhy,
    this.recall = const [],
    this.fillOrder,
    this.fillOrderHint,
  });

  /// The order the boxes fill in, by slot index, when it isn't left to
  /// right. The conclusion fills its closing thought (which echoes the
  /// hook) first, then the restated thesis (owner, 2026-12-18). The boxes
  /// stay in essay order on the page.
  final List<int>? fillOrder;

  /// Said in the coach line when [fillOrder] is set.
  final String? fillOrderHint;

  /// Slot indices in fill order.
  List<int> get order =>
      fillOrder ?? [for (var i = 0; i < slots.length; i++) i];

  /// Sentence types from earlier paragraphs to pin above this one, in the
  /// order given: the thesis above a body paragraph; the hook and thesis
  /// above the conclusion, whose closing and restatement echo them.
  final List<String> recall;

  final String id;
  final String name;
  final Family family;

  /// The paragraph's star sentence type (Intro: the thesis), spotlighted
  /// with [spotlightWhy] when the paragraph is done (owner, 2026-12-18).
  final String? spotlight;
  final String? spotlightWhy;

  /// Sentence type ids, in order. Repeats are allowed (two Details).
  final List<String> slots;

  /// When false (the default), sentences of a repeated type are
  /// interchangeable. When true, each must go in its own slot and
  /// [orderReason] is the hint shown when a kid swaps them.
  final bool orderMatters;
  final String? orderReason;

  factory ParagraphSpec.fromJson(Map<String, Object?> j) => ParagraphSpec(
    id: j['id'] as String,
    name: j['name'] as String,
    family: _family(j['family']),
    slots: (j['slots'] as List).cast<String>(),
    orderMatters: (j['orderMatters'] as bool?) ?? false,
    orderReason: j['orderReason'] as String?,
    spotlight: (j['spotlight'] as Map?)?['type'] as String?,
    spotlightWhy: (j['spotlight'] as Map?)?['why'] as String?,
    recall: ((j['recall'] as List?) ?? const []).cast<String>(),
    fillOrder: (j['fillOrder'] as List?)?.cast<int>(),
    fillOrderHint: j['fillOrderHint'] as String?,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'family': family.name,
    'slots': slots,
    if (orderMatters) 'orderMatters': true,
    if (orderReason != null) 'orderReason': orderReason,
    if (spotlight != null)
      'spotlight': {'type': spotlight, 'why': ?spotlightWhy},
    if (recall.isNotEmpty) 'recall': recall,
    if (fillOrder != null) 'fillOrder': fillOrder,
    if (fillOrderHint != null) 'fillOrderHint': fillOrderHint,
  };

  /// For a repeated type in an ordered paragraph: which one slot [s] is
  /// (1, 2, …), so boxes read "Background 1", "Background 2". Null when the
  /// type isn't repeated or order doesn't matter.
  int? orderNumber(int s) {
    if (!orderMatters) return null;
    final type = slots[s];
    if (slots.where((x) => x == type).length < 2) return null;
    return slots.take(s + 1).where((x) => x == type).length;
  }

  /// Whether slot [s] follows a slot of the same type in an ordered
  /// paragraph (draw a "then" arrow before it).
  bool followsInOrder(int s) =>
      s > 0 && orderNumber(s) != null && slots[s - 1] == slots[s];

  /// The slot holding the spotlight sentence, if any.
  int? get spotlightSlot {
    final i = spotlight == null ? -1 : slots.indexOf(spotlight!);
    return i < 0 ? null : i;
  }
}

/// A structure: paragraphs, and the sentence types their slots use.
class EssayTemplate {
  const EssayTemplate({
    required this.id,
    required this.name,
    required this.types,
    required this.paragraphs,
  });

  final String id;
  final String name;

  /// In display order. Color is auto-assigned in this order within each
  /// family (see palette.dart).
  final List<SentenceType> types;
  final List<ParagraphSpec> paragraphs;

  SentenceType type(String id) => types.firstWhere((t) => t.id == id);

  /// Where paragraph [p] recalls [typeId] from: the nearest earlier
  /// paragraph with that type, and its slot.
  ({int paragraph, int slot})? recallSpot(int p, String typeId) {
    for (var q = p - 1; q >= 0; q--) {
      final s = paragraphs[q].slots.indexOf(typeId);
      if (s >= 0) return (paragraph: q, slot: s);
    }
    return null;
  }

  /// Where the thesis sits: the intro paragraph's spotlight. Pinned above
  /// the body paragraphs and the conclusion (owner, 2026-12-18).
  ({int paragraph, int slot})? get thesisSpot {
    for (final (i, p) in paragraphs.indexed) {
      final s = p.spotlightSlot;
      if (p.family == Family.intro && s != null) {
        return (paragraph: i, slot: s);
      }
    }
    return null;
  }

  factory EssayTemplate.fromJson(Map<String, Object?> j) => EssayTemplate(
    id: j['id'] as String,
    name: j['name'] as String,
    types: [
      for (final t in j['types'] as List)
        SentenceType.fromJson(t as Map<String, Object?>),
    ],
    paragraphs: [
      for (final p in j['paragraphs'] as List)
        ParagraphSpec.fromJson(p as Map<String, Object?>),
    ],
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'types': [for (final t in types) t.toJson()],
    'paragraphs': [for (final p in paragraphs) p.toJson()],
  };
}

/// One sentence of an essay, filling one slot.
class Sentence {
  const Sentence({required this.text, this.tip, this.hint});

  /// The whole sentence, tip included.
  final String text;

  /// Lead transition words ("For example,"), a prefix of [text]. Shown in
  /// the type's darker shade, and bold on Level 3 cards.
  final String? tip;

  /// A custom hint, replacing the default built from the type's job.
  final String? hint;

  /// [text] split into the tip and the rest. The tip is only honoured when
  /// it really is a prefix of the text.
  (String tip, String rest) get split {
    final t = tip;
    if (t == null || t.isEmpty || !text.startsWith(t)) return ('', text);
    return (t, text.substring(t.length));
  }

  factory Sentence.fromJson(Map<String, Object?> j) => Sentence(
    text: j['text'] as String,
    tip: j['tip'] as String?,
    hint: j['hint'] as String?,
  );

  Map<String, Object?> toJson() => {
    'text': text,
    if (tip != null) 'tip': tip,
    if (hint != null) 'hint': hint,
  };
}

/// An essay on a template: a title plus one sentence per slot.
class Essay {
  const Essay({
    required this.id,
    required this.templateId,
    required this.title,
    required this.paragraphs,
    this.personal = false,
    this.reasons = const [],
  });

  /// The thesis's reasons, word for word and in order: reason k is what
  /// body paragraph k backs up. A child marks them in the thesis and gives
  /// each a creature (owner, 2026-12-18).
  final List<String> reasons;

  final String id;
  final String templateId;
  final String title;

  /// A personal essay ("About me"), as opposed to an opinion essay.
  final bool personal;

  /// paragraphs[p][s] fills slot s of the template's paragraph p.
  final List<List<Sentence>> paragraphs;

  factory Essay.fromJson(Map<String, Object?> j) => Essay(
    id: j['id'] as String,
    templateId: j['templateId'] as String,
    title: j['title'] as String,
    personal: (j['personal'] as bool?) ?? false,
    reasons: ((j['reasons'] as List?) ?? const []).cast<String>(),
    paragraphs: [
      for (final p in j['paragraphs'] as List)
        [
          for (final s in p as List)
            Sentence.fromJson(s as Map<String, Object?>),
        ],
    ],
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'templateId': templateId,
    'title': title,
    if (personal) 'personal': true,
    if (reasons.isNotEmpty) 'reasons': reasons,
    'paragraphs': [
      for (final p in paragraphs) [for (final s in p) s.toJson()],
    ],
  };
}

/// Everything the game plays from: templates and the essays written on them.
class ContentLibrary {
  const ContentLibrary({required this.templates, required this.essays});

  final List<EssayTemplate> templates;
  final List<Essay> essays;

  EssayTemplate template(String id) => templates.firstWhere((t) => t.id == id);
  Essay essay(String id) => essays.firstWhere((e) => e.id == id);

  /// Other essays on the same template: the source of Level 6 distractors.
  List<Essay> siblings(Essay e) => [
    for (final o in essays)
      if (o.templateId == e.templateId && o.id != e.id) o,
  ];

  factory ContentLibrary.fromJson(Map<String, Object?> j) => ContentLibrary(
    templates: [
      for (final t in j['templates'] as List)
        EssayTemplate.fromJson(t as Map<String, Object?>),
    ],
    essays: [
      for (final e in j['essays'] as List)
        Essay.fromJson(e as Map<String, Object?>),
    ],
  );

  Map<String, Object?> toJson() => {
    'templates': [for (final t in templates) t.toJson()],
    'essays': [for (final e in essays) e.toJson()],
  };
}
