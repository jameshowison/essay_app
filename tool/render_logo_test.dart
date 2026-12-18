// Renders the logo (lib/ui/celebrate/axolotl_sprite.dart, AxolotlLogoPainter)
// to the PNGs the launcher icons are generated from. Run after changing the
// logo, then regenerate the icons:
//
//   flutter test tool/render_logo_test.dart
//   dart run flutter_launcher_icons
//
// Lives in tool/ so the normal test run doesn't rewrite assets.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:essay_app/ui/celebrate/axolotl_sprite.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> render(CustomPainter painter, String path, {int px = 1024}) async {
  final recorder = ui.PictureRecorder();
  painter.paint(Canvas(recorder), Size.square(px.toDouble()));
  final image = await recorder.endRecording().toImage(px, px);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('render logo PNGs', () async {
    // Full icon: paper background, no transparency (iOS rejects alpha).
    await render(AxolotlLogoPainter(), 'assets/branding/icon.png');
    // Android adaptive foreground: transparent, inside the 66% safe zone.
    await render(
      AxolotlLogoPainter(background: false, inset: 0.62),
      'assets/branding/icon_foreground.png',
    );
  });
}
