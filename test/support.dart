import 'dart:convert';
import 'dart:io';

import 'package:essay_app/core/model.dart';

/// The bundled content, read straight from disk (no Flutter bundle needed).
ContentLibrary loadContentFromDisk() {
  List<Map<String, Object?>> folder(String dir) {
    final files =
        Directory(dir)
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.json'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    return [
      for (final f in files)
        jsonDecode(f.readAsStringSync()) as Map<String, Object?>,
    ];
  }

  return ContentLibrary(
    templates: [
      for (final j in folder('assets/content/templates'))
        EssayTemplate.fromJson(j),
    ],
    essays: [
      for (final j in folder('assets/content/essays')) Essay.fromJson(j),
    ],
  );
}
