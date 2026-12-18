import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'store.dart';

/// One JSON file per key under the app-support folder.
class FileStore implements Store {
  Directory? _dir;

  Future<File> _file(String key) async {
    final dir = _dir ??= Directory(
      '${(await getApplicationSupportDirectory()).path}/store',
    );
    if (!dir.existsSync()) await dir.create(recursive: true);
    return File('${dir.path}/${checkKey(key)}.json');
  }

  @override
  Future<String?> read(String key) async {
    final f = await _file(key);
    return f.existsSync() ? f.readAsString() : null;
  }

  @override
  Future<void> write(String key, String value) async {
    final f = await _file(key);
    // Write then rename, so a crash mid-write never leaves half a file.
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(value, flush: true);
    await tmp.rename(f.path);
  }

  @override
  Future<void> delete(String key) async {
    final f = await _file(key);
    if (f.existsSync()) await f.delete();
  }
}

Store createPlatformStore() => FileStore();
