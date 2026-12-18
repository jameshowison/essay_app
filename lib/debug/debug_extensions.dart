// Registers every debug-only Marionette extension. Called from main() behind
// kDebugMode, so release builds tree-shake all of it away.
//
// Extensions (call_custom_extension, MCP only; the CLI can't call them):
//   resetUi         back to the first screen
//   seedState       name=empty|two_kids|list
//   describeLayout  the MediaQuery the app lays out with
//
// openFiles/importFile come with the authoring import (not built yet).

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'describe_layout.dart';
import 'reset_ui.dart';
import 'seed_state.dart';

void registerDebugExtensions(ProviderContainer container) {
  registerResetUi();
  registerSeedState(container);
  registerDescribeLayout();
}
