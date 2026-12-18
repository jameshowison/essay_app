import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/levels.dart';
import '../../core/model.dart';
import '../../core/progress.dart';
import '../../debug/build_stamp.dart';
import '../../state/providers.dart';
import '../play/play_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/stars.dart';

/// Home: pick today's essay and a level (storyboard "1 · Home").
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, required this.profile});

  final Profile profile;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String? _essayId;

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentProvider);
    final progress = ref.watch(progressProvider(widget.profile.id));
    return Scaffold(
      body: SafeArea(
        child: switch ((content, progress)) {
          (AsyncData(value: final lib), AsyncData(value: final prog)) => _body(
            lib,
            prog,
          ),
          (AsyncError(:final error), _) || (_, AsyncError(:final error)) =>
            Center(child: Text('Couldn’t load: $error')),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }

  Widget _body(ContentLibrary lib, Progress prog) {
    final essay = lib.essays.firstWhere(
      (e) => e.id == _essayId,
      orElse: () => lib.essays.first,
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 16, 32, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Grow Your Essay', style: heading(36)),
              const SizedBox(width: 12),
              const BuildStamp(),
              const Spacer(),
              ActionChip(
                key: const ValueKey('switch_profile'),
                avatar: Text(
                  widget.profile.avatar,
                  style: const TextStyle(fontSize: 20),
                ),
                label: Text(
                  widget.profile.name,
                  style: heading(18, weight: 500),
                ),
                backgroundColor: Neutral.sheet,
                side: const BorderSide(color: Neutral.buttonEdge, width: 2),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Drag each sentence where it belongs. Follow the colors!',
            style: TextStyle(fontSize: 19, color: Neutral.body),
          ),
          const SizedBox(height: 24),
          Text('Today’s essay', style: heading(20, color: Neutral.muted)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final e in lib.essays)
                ChoiceChip(
                  key: ValueKey('essay_${e.id}'),
                  label: Text(e.title, style: heading(18, weight: 500)),
                  selected: e.id == essay.id,
                  showCheckmark: false,
                  selectedColor: Neutral.white,
                  backgroundColor: Neutral.chip,
                  side: BorderSide(
                    color: e.id == essay.id ? Neutral.ink : Neutral.buttonEdge,
                    width: e.id == essay.id ? 3 : 2,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  onSelected: (_) => setState(() => _essayId = e.id),
                ),
            ],
          ),
          const SizedBox(height: 28),
          LayoutBuilder(
            builder: (context, c) {
              final cols = c.maxWidth > 1000 ? 5 : (c.maxWidth > 640 ? 3 : 2);
              final w = (c.maxWidth - (cols - 1) * 16) / cols;
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  for (final level in LevelSpec.all)
                    SizedBox(
                      width: w,
                      child: _LevelCard(
                        level: level,
                        stars: prog.starsFor(essay.id, level.number),
                        lockedReason: _lockedReason(lib, essay, prog, level),
                        onPlay: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            settings: RouteSettings(
                              name:
                                  'play level ${level.number} '
                                  '"${essay.title}"',
                            ),
                            builder: (_) => PlayScreen(
                              roundKey: (
                                profileId: widget.profile.id,
                                essayId: essay.id,
                                level: level.number,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  String? _lockedReason(
    ContentLibrary lib,
    Essay essay,
    Progress prog,
    LevelSpec level,
  ) {
    if (!prog.isUnlocked(essay.id, level.number)) {
      return 'Finish level ${level.number - 1}';
    }
    if (level.distractors > 0 && lib.siblings(essay).isEmpty) {
      return 'Needs a second essay';
    }
    return null;
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.level,
    required this.stars,
    required this.lockedReason,
    required this.onPlay,
  });

  final LevelSpec level;
  final int? stars;
  final String? lockedReason;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final locked = lockedReason != null;
    return Opacity(
      opacity: locked ? 0.6 : 1,
      child: Container(
        height: 250,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Neutral.sheet,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Neutral.buttonEdge, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Level ${level.number}',
                  style: const TextStyle(fontSize: 15, color: Neutral.muted),
                ),
                const Spacer(),
                if (stars != null) StarRow(stars: stars!),
              ],
            ),
            const SizedBox(height: 6),
            Text(level.name, style: heading(22)),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                level.blurb,
                style: const TextStyle(
                  fontSize: 16,
                  color: Neutral.body,
                  height: 1.3,
                ),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: locked
                  ? Row(
                      children: [
                        const Icon(
                          Icons.lock_outline_rounded,
                          size: 20,
                          color: Neutral.muted,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            lockedReason!,
                            style: const TextStyle(
                              fontSize: 15,
                              color: Neutral.muted,
                            ),
                          ),
                        ),
                      ],
                    )
                  : FilledButton(
                      key: ValueKey('play_level_${level.number}'),
                      onPressed: onPlay,
                      child: Text(stars == null ? 'Play' : 'Play again'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
