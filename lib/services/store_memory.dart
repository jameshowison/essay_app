import 'store.dart';

/// In-memory [Store]: the fallback platform implementation, and the fake
/// used by tests.
class MemoryStore implements Store {
  final Map<String, String> data = {};

  @override
  Future<String?> read(String key) async => data[checkKey(key)];

  @override
  Future<void> write(String key, String value) async =>
      data[checkKey(key)] = value;

  @override
  Future<void> delete(String key) async => data.remove(checkKey(key));
}

Store createPlatformStore() => MemoryStore();
