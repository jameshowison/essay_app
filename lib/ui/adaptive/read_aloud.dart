/// Platform differences in the UI live in this folder, and read the platform
/// from the theme (TECH_GUIDE.md §3.1), so a test can render any platform
/// with `ThemeData(platform: ...)`.
library;

import 'package:flutter/material.dart';

/// Read-aloud is parked on Linux (no flutter_tts support there).
bool canReadAloud(BuildContext context) =>
    Theme.of(context).platform != TargetPlatform.linux;
