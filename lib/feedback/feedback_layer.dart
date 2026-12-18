/// Tester feedback: hold two fingers still anywhere for a moment (or
/// right-click on a desktop) to write a note about the current screen.
///
/// Each note is saved through the app's [Store] as `feedback.<time>` with
/// the screen name, the recent activity, a screenshot and the build. Pull
/// them off a device with `scripts/pull_feedback.sh <device>`.
///
/// On in debug builds, and in release builds made with
/// `--dart-define=FEEDBACK=true` (`scripts/ipad_test_install.sh`). Off in
/// store builds.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../build_info.dart';
import '../services/store.dart';
import '../state/providers.dart';
import '../ui/theme/app_theme.dart';
import 'activity_log.dart';

const bool kFeedbackEnabled = kDebugMode || bool.fromEnvironment('FEEDBACK');

/// How long two fingers must stay down, and how far they may wander.
const kFeedbackHold = Duration(milliseconds: 700);
const double kFeedbackSlop = 24;

/// One saved note, as stored.
Map<String, Object?> feedbackRecord({
  required DateTime at,
  required String text,
  required ActivityLog log,
  required Size screenSize,
  Uint8List? png,
}) => {
  'at': at.toIso8601String(),
  'build': kBuildRef,
  'screen': log.screen,
  'lastAction': log.last?.text,
  'recent': [for (final e in log.entries.reversed.take(15)) e.toJson()],
  'text': text,
  'screenSize': '${screenSize.width.round()}x${screenSize.height.round()}',
  if (png != null) 'screenshotPng': base64Encode(png),
};

String feedbackKey(DateTime at) {
  String two(int n) => n.toString().padLeft(2, '0');
  return 'feedback.${at.year}${two(at.month)}${two(at.day)}-'
      '${two(at.hour)}${two(at.minute)}${two(at.second)}';
}

class FeedbackLayer extends ConsumerStatefulWidget {
  const FeedbackLayer({
    super.key,
    required this.navigatorKey,
    required this.child,
    this.screenshots = true,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  /// Off in widget tests, where `toImage` can't finish on the fake clock.
  final bool screenshots;

  @override
  ConsumerState<FeedbackLayer> createState() => _FeedbackLayerState();
}

class _FeedbackLayerState extends ConsumerState<FeedbackLayer> {
  final _boundary = GlobalKey();
  final _down = <int, Offset>{};
  Timer? _hold;
  bool _open = false;
  String? _toast;
  Timer? _toastTimer;

  @override
  void dispose() {
    _hold?.cancel();
    _toastTimer?.cancel();
    super.dispose();
  }

  void _onDown(PointerDownEvent e) {
    if (e.kind == PointerDeviceKind.mouse &&
        e.buttons & kSecondaryMouseButton != 0) {
      _start();
      return;
    }
    _down[e.pointer] = e.position;
    _hold?.cancel();
    if (_down.length == 2) _hold = Timer(kFeedbackHold, _start);
  }

  void _onMove(PointerMoveEvent e) {
    final from = _down[e.pointer];
    if (from != null && (e.position - from).distance > kFeedbackSlop) {
      _hold?.cancel();
    }
  }

  void _onUp(PointerEvent e) {
    _down.remove(e.pointer);
    _hold?.cancel();
  }

  Future<Uint8List?> _screenshot() async {
    try {
      final ro = _boundary.currentContext?.findRenderObject();
      if (ro is! RenderRepaintBoundary) return null;
      final ratio = math.min(1.0, MediaQuery.devicePixelRatioOf(context));
      final image = await ro.toImage(pixelRatio: ratio);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return data?.buffer.asUint8List();
    } catch (e) {
      debugPrint('feedback screenshot failed: $e');
      return null;
    }
  }

  Future<void> _start() async {
    _hold?.cancel();
    _down.clear();
    final nav = widget.navigatorKey.currentContext;
    if (_open || nav == null) return;
    _open = true;
    unawaited(HapticFeedback.mediumImpact());
    final at = DateTime.now();
    final size = MediaQuery.sizeOf(context);
    final png = widget.screenshots ? await _screenshot() : null;
    final log = activityLog;
    if (!nav.mounted) return;
    final text = await showDialog<String>(
      context: nav,
      builder: (_) => FeedbackSheet(log: log, screenshot: png),
    );
    _open = false;
    if (text == null || text.trim().isEmpty) return;
    final store = ref.read(storeProvider);
    await _save(store, at, text.trim(), log, size, png);
  }

  Future<void> _save(
    Store store,
    DateTime at,
    String text,
    ActivityLog log,
    Size size,
    Uint8List? png,
  ) async {
    final record = feedbackRecord(
      at: at,
      text: text,
      log: log,
      screenSize: size,
      png: png,
    );
    try {
      await store.write(feedbackKey(at), jsonEncode(record));
      log.add('saved feedback');
      _showToast('Feedback saved. Thank you!');
    } catch (e) {
      _showToast('Couldn’t save feedback: $e');
    }
  }

  void _showToast(String text) {
    if (!mounted) return;
    setState(() => _toast = text);
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _toast = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _onDown,
      onPointerMove: _onMove,
      onPointerUp: _onUp,
      onPointerCancel: _onUp,
      child: Stack(
        children: [
          RepaintBoundary(key: _boundary, child: widget.child),
          if (_toast != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 32,
              child: Center(child: _Toast(text: _toast!)),
            ),
        ],
      ),
    );
  }
}

class _Toast extends StatelessWidget {
  const _Toast({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: const ValueKey('feedback_toast'),
      color: Neutral.ink,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Text(
          text,
          style: const TextStyle(color: Neutral.white, fontSize: 16),
        ),
      ),
    );
  }
}

/// The note dialog. Pops with the text, or null on Cancel.
class FeedbackSheet extends StatefulWidget {
  const FeedbackSheet({super.key, required this.log, this.screenshot});

  final ActivityLog log;
  final Uint8List? screenshot;

  @override
  State<FeedbackSheet> createState() => _FeedbackSheetState();
}

class _FeedbackSheetState extends State<FeedbackSheet> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final last = widget.log.last?.text ?? 'nothing yet';
    final small = TextStyle(color: Neutral.muted, fontSize: 14);
    return AlertDialog(
      backgroundColor: Neutral.sheet,
      title: Text('Feedback', style: heading(24, weight: 600)),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.screenshot != null)
                Center(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Neutral.cardEdge),
                    ),
                    child: Image.memory(widget.screenshot!, height: 160),
                  ),
                ),
              const SizedBox(height: 12),
              Text('Screen: ${widget.log.screen}', style: small),
              Text(
                'Last action: $last',
                key: const ValueKey('feedback_last'),
                style: small,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('feedback_text'),
                controller: _text,
                autofocus: true,
                minLines: 3,
                maxLines: 8,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText:
                      'What happened, or what should change? '
                      'Tap the microphone on the keyboard to dictate.',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('feedback_cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('feedback_save'),
          onPressed: () => Navigator.of(context).pop(_text.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
