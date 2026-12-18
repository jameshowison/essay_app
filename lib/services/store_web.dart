import 'package:web/web.dart' as web;

import 'store.dart';

/// Browser local storage, under a prefix.
class WebStore implements Store {
  static const _prefix = 'grow_your_essay.';

  @override
  Future<String?> read(String key) async =>
      web.window.localStorage.getItem('$_prefix${checkKey(key)}');

  @override
  Future<void> write(String key, String value) async =>
      web.window.localStorage.setItem('$_prefix${checkKey(key)}', value);

  @override
  Future<void> delete(String key) async =>
      web.window.localStorage.removeItem('$_prefix${checkKey(key)}');
}

Store createPlatformStore() => WebStore();
