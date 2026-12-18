/// Read-aloud, behind one façade (TECH_GUIDE.md §2).
///
/// flutter_tts covers iOS, Android, macOS, Windows and web. Linux is parked:
/// the UI hides the button there (`lib/ui/adaptive/read_aloud.dart`), so
/// this is never called on Linux.
library;

import 'package:flutter_tts/flutter_tts.dart';

class Speech {
  FlutterTts? _tts;

  Future<void> speak(String text) async {
    final tts = _tts ??= FlutterTts();
    await tts.stop();
    await tts.setSpeechRate(0.45);
    await tts.speak(text);
  }

  Future<void> stop() async => _tts?.stop();
}
