// Debug-only Marionette extension `seedState`: puts the app into a named
// fixture state in one call, through the app's real providers.
//
//   call_custom_extension(extension: "seedState", args: {"name": "two_kids"})
//   call_custom_extension(extension: "seedState", args: {"name": "list"})

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marionette_flutter/marionette_flutter.dart';

import '../core/progress.dart';
import '../state/providers.dart';

Map<String, Future<void> Function(ProviderContainer)> debugFixtures = {
  'empty': (c) async {
    final store = c.read(storeProvider);
    for (final p in await c.read(profilesProvider.future)) {
      await store.delete(progressKey(p.id));
    }
    await store.delete('profiles');
  },
  // Two children: Ana has finished levels 1–4 of the libraries essay, Ben
  // has played nothing.
  'two_kids': (c) async {
    await debugFixtures['empty']!(c);
    final store = c.read(storeProvider);
    await store.write(
      'profiles',
      jsonEncode([
        const Profile(id: 'ana', name: 'Ana', avatar: '🦊').toJson(),
        const Profile(id: 'ben', name: 'Ben', avatar: '🐢').toJson(),
      ]),
    );
    await store.write(
      progressKey('ana'),
      jsonEncode(
        const Progress({
          'libraries': {1: 3, 2: 2, 3: 3, 4: 1},
        }).toJson(),
      ),
    );
  },
};

void registerSeedState(ProviderContainer container) {
  registerMarionetteExtension(
    name: 'seedState',
    description:
        'Load a named fixture state (param name; "list" lists them). '
        'Follow with resetUi.',
    callback: (params) async {
      final name = params['name'] ?? 'list';
      if (name == 'list') {
        return MarionetteExtensionResult.success({
          'fixtures': debugFixtures.keys.join(','),
        });
      }
      final seed = debugFixtures[name];
      if (seed == null) {
        return MarionetteExtensionResult.error(0, 'no fixture "$name"');
      }
      await seed(container);
      container.invalidate(profilesProvider);
      container.invalidate(progressProvider);
      return MarionetteExtensionResult.success({'seeded': name});
    },
  );
}
