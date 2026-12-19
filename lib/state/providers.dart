/// App-wide state (Riverpod). Data layers are listed in
/// `lib/core/progress.dart`.
library;

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/model.dart';
import '../core/progress.dart';
import '../core/validate.dart';
import '../services/speech.dart';
import '../services/store.dart';

final storeProvider = Provider<Store>((ref) => createStore());

final speechProvider = Provider<Speech>((ref) {
  final s = Speech();
  ref.onDispose(s.stop);
  return s;
});

/// Loads every template and essay bundled under `assets/content/`.
Future<ContentLibrary> loadBundledContent(AssetBundle bundle) async {
  final manifest = await AssetManifest.loadFromAssetBundle(bundle);
  final all = manifest.listAssets();
  Future<List<Map<String, Object?>>> folder(String prefix) async => [
    for (final path in all.where((p) => p.startsWith(prefix)).toList()..sort())
      jsonDecode(await bundle.loadString(path)) as Map<String, Object?>,
  ];
  final lib = ContentLibrary(
    templates: [
      for (final j in await folder('assets/content/templates/'))
        EssayTemplate.fromJson(j),
    ],
    essays: [
      for (final j in await folder('assets/content/essays/')) Essay.fromJson(j),
    ],
  );
  final problems = validateLibrary(lib);
  if (problems.isNotEmpty) {
    throw FormatException(
      'Bundled content has problems:\n${problems.join('\n')}',
    );
  }
  return lib;
}

final contentProvider = FutureProvider<ContentLibrary>(
  (ref) => loadBundledContent(rootBundle),
);

/// The children on this device (device layer).
class ProfilesNotifier extends AsyncNotifier<List<Profile>> {
  static const _key = 'profiles';

  Store get _store => ref.read(storeProvider);

  @override
  Future<List<Profile>> build() async {
    final raw = await _store.read(_key);
    if (raw == null) return const [];
    return [
      for (final j in jsonDecode(raw) as List)
        Profile.fromJson(j as Map<String, Object?>),
    ];
  }

  Future<void> _save(List<Profile> list) async {
    state = AsyncData(list);
    await _store.write(_key, jsonEncode([for (final p in list) p.toJson()]));
  }

  Future<Profile> add(String name, String avatar) async {
    final list = await future;
    final p = Profile(
      id: 'p${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}',
      name: name.trim(),
      avatar: avatar,
    );
    await _save([...list, p]);
    return p;
  }

  /// Removes the profile and everything stored under its id.
  Future<void> remove(String id) async {
    final list = await future;
    await _save([
      for (final p in list)
        if (p.id != id) p,
    ]);
    await _store.delete(progressKey(id));
  }
}

final profilesProvider = AsyncNotifierProvider<ProfilesNotifier, List<Profile>>(
  ProfilesNotifier.new,
);

String progressKey(String profileId) => 'progress.$profileId';

/// One child's stars and unlocked levels (per-profile layer).
class ProgressNotifier extends AsyncNotifier<Progress> {
  ProgressNotifier(this.profileId);
  final String profileId;

  Store get _store => ref.read(storeProvider);

  @override
  Future<Progress> build() async {
    final raw = await _store.read(progressKey(profileId));
    if (raw == null) return const Progress();
    return Progress.fromJson(jsonDecode(raw) as Map<String, Object?>);
  }

  Future<void> record(String essayId, int level, int stars) =>
      _save((p) => p.record(essayId, level, stars));

  Future<void> setCreatures(String essayId, List<String> chosen) =>
      _save((p) => p.withCreatures(essayId, chosen));

  Future<void> _save(Progress Function(Progress) change) async {
    final now = change(await future);
    state = AsyncData(now);
    await _store.write(progressKey(profileId), jsonEncode(now.toJson()));
  }
}

final progressProvider =
    AsyncNotifierProvider.family<ProgressNotifier, Progress, String>(
      ProgressNotifier.new,
    );
