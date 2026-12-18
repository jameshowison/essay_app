// Dev-only preview of every axolotl morph × pose, the Flutter counterpart of
// docs/design/axolotl-sprites/index.html. Use it when adding a pose or morph:
//
//   FLUTTER_TARGET=dev/sprite_sheet.dart bash scripts/dev_run.sh macos
import 'package:essay_app/core/palette.dart';
import 'package:essay_app/ui/celebrate/axolotl_sprite.dart';
import 'package:essay_app/ui/theme/app_theme.dart';
import 'package:essay_app/ui/theme/axolotl_colors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:marionette_flutter/marionette_flutter.dart';
import 'package:essay_app/core/model.dart';

void main() {
  if (kDebugMode) MarionetteBinding.ensureInitialized();
  runApp(const _Sheet());
}

class _Sheet extends StatelessWidget {
  const _Sheet();

  @override
  Widget build(BuildContext context) {
    // Props in the intro's type colors, as after finishing an intro.
    final accents = [
      for (final s in familyShades[Family.intro]!) Color(s.fill),
    ];
    return MaterialApp(
      theme: buildTheme(),
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final m in AxolotlMorph.all)
                for (final p in AxolotlPose.values)
                  Column(
                    children: [
                      AxolotlSprite(
                        key: ValueKey('sprite_${m.id}_${p.name}'),
                        morph: m,
                        pose: p,
                        accents: accents,
                        labels: const [
                          'intro',
                          'body 1',
                          'body 2',
                          'conclusion',
                        ],
                        width: 260,
                      ),
                      Text('${m.name} · ${p.name}'),
                    ],
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
