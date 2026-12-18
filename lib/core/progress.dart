/// Profiles and per-child progress (DESIGN.md §6, TECH_GUIDE.md §4).
///
/// Data layers, decided before building (TECH_GUIDE.md §4):
///
/// | Layer       | What                                   | Store key            |
/// |-------------|----------------------------------------|----------------------|
/// | Shared      | templates, essays (bundled for now)    | (asset)              |
/// | Per profile | stars, unlocked levels                 | `progress.<profile>` |
/// | Device      | the profile list                       | `profiles`           |
///
/// Per-profile data is keyed by profile id from the start. Removing a
/// profile removes everything under its id.
library;

/// A child on this device: an id, a name and an avatar. The avatar is an
/// emoji, never a color, because color means sentence type.
class Profile {
  const Profile({required this.id, required this.name, required this.avatar});

  final String id;
  final String name;
  final String avatar;

  factory Profile.fromJson(Map<String, Object?> j) => Profile(
    id: j['id'] as String,
    name: j['name'] as String,
    avatar: j['avatar'] as String,
  );

  Map<String, Object?> toJson() => {'id': id, 'name': name, 'avatar': avatar};
}

const List<String> kAvatars = ['🦊', '🐢', '🦉', '🐙', '🦄', '🐝', '🐸', '🐼'];

/// Best stars per essay × level for one child.
class Progress {
  const Progress([this.stars = const {}]);

  /// essay id -> level number -> best stars (1–3).
  final Map<String, Map<int, int>> stars;

  int? starsFor(String essayId, int level) => stars[essayId]?[level];

  bool isDone(String essayId, int level) => starsFor(essayId, level) != null;

  /// Level N+1 of an essay opens when level N is finished.
  bool isUnlocked(String essayId, int level) =>
      level == 1 || isDone(essayId, level - 1);

  /// Keeps the best result.
  Progress record(String essayId, int level, int newStars) {
    final old = starsFor(essayId, level) ?? 0;
    if (newStars <= old) return this;
    return Progress({
      ...stars,
      essayId: {...?stars[essayId], level: newStars},
    });
  }

  /// Version 2 added Level 4, Conclusion (2026-12-18). Older files'
  /// Levels 4 and 5 move up to 5 and 6.
  static const version = 2;

  factory Progress.fromJson(Map<String, Object?> j) {
    final old = ((j['version'] as int?) ?? 1) < 2;
    int moved(int l) => old && l >= 4 ? l + 1 : l;
    return Progress({
      for (final e in (j['stars'] as Map? ?? const {}).entries)
        e.key as String: {
          for (final l in (e.value as Map).entries)
            moved(int.parse(l.key as String)): l.value as int,
        },
    });
  }

  Map<String, Object?> toJson() => {
    'version': version,
    'stars': {
      for (final e in stars.entries)
        e.key: {for (final l in e.value.entries) '${l.key}': l.value},
    },
  };
}
