/// Key -> JSON text storage, behind one façade (TECH_GUIDE.md §3.1).
///
/// `store_io.dart` keeps one file per key in the app-support folder;
/// `store_web.dart` uses browser storage. Shared code only sees [Store].
library;

import 'store_memory.dart'
    if (dart.library.io) 'store_io.dart'
    if (dart.library.js_interop) 'store_web.dart'
    as platform;

abstract interface class Store {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// The store for the platform the app is running on.
Store createStore() => platform.createPlatformStore();

/// Keys are restricted so they are safe as file names everywhere.
String checkKey(String key) {
  if (!RegExp(r'^[a-zA-Z0-9._-]+$').hasMatch(key)) {
    throw ArgumentError.value(key, 'key', 'use letters, digits, . _ -');
  }
  return key;
}
