import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/progress.dart';
import '../../debug/build_stamp.dart';
import '../../state/providers.dart';
import '../celebrate/axolotl_sprite.dart';
import '../home/home_screen.dart';
import '../theme/app_theme.dart';

/// "Who's playing?": a simple profile picker, name + avatar (DESIGN.md §6).
/// Switching is one tap, no grown-up check.
class ProfilePicker extends ConsumerWidget {
  const ProfilePicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profiles = ref.watch(profilesProvider);
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            const Positioned(top: 8, left: 12, child: BuildStamp()),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    const AxolotlLogo(size: 140),
                    const SizedBox(height: 12),
                    Text('Grow Your Essay', style: heading(44)),
                    const SizedBox(height: 8),
                    const Text(
                      'Who’s playing?',
                      style: TextStyle(fontSize: 22, color: Neutral.body),
                    ),
                    const SizedBox(height: 32),
                    switch (profiles) {
                      AsyncData(:final value) => Wrap(
                        spacing: 24,
                        runSpacing: 24,
                        alignment: WrapAlignment.center,
                        children: [
                          for (final p in value)
                            _ProfileTile(
                              key: ValueKey('profile_${p.id}'),
                              avatar: p.avatar,
                              name: p.name,
                              onTap: () => _open(context, p),
                            ),
                          _ProfileTile(
                            key: const ValueKey('add_profile'),
                            avatar: '＋',
                            name: 'Add me',
                            onTap: () => _add(context, ref),
                          ),
                        ],
                      ),
                      AsyncError(:final error) => Text('Couldn’t load: $error'),
                      _ => const CircularProgressIndicator(),
                    },
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, Profile p) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: RouteSettings(name: 'home (${p.name})'),
        builder: (_) => HomeScreen(profile: p),
      ),
    );
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (_) => const _AddProfileDialog(),
    );
    if (result == null) return;
    final p = await ref
        .read(profilesProvider.notifier)
        .add(result.$1, result.$2);
    if (context.mounted) _open(context, p);
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    super.key,
    required this.avatar,
    required this.name,
    required this.onTap,
  });

  final String avatar;
  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        width: 150,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: Neutral.sheet,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Neutral.buttonEdge, width: 2),
        ),
        child: Column(
          children: [
            Text(avatar, style: const TextStyle(fontSize: 56)),
            const SizedBox(height: 8),
            Text(name, style: heading(22), overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

class _AddProfileDialog extends StatefulWidget {
  const _AddProfileDialog();

  @override
  State<_AddProfileDialog> createState() => _AddProfileDialogState();
}

class _AddProfileDialogState extends State<_AddProfileDialog> {
  final _name = TextEditingController();
  String _avatar = kAvatars.first;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (_name.text.trim().isEmpty) return;
    Navigator.of(context).pop((_name.text.trim(), _avatar));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Neutral.sheet,
      title: Text('Add a player', style: heading(26)),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              key: const ValueKey('profile_name'),
              controller: _name,
              autofocus: true,
              style: const TextStyle(fontSize: 22),
              decoration: const InputDecoration(labelText: 'Your name'),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final a in kAvatars)
                  InkWell(
                    key: ValueKey('avatar_$a'),
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => setState(() => _avatar = a),
                    child: Container(
                      width: 60,
                      height: 60,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: a == _avatar
                              ? Neutral.ink
                              : Neutral.buttonEdge,
                          width: a == _avatar ? 3 : 2,
                        ),
                      ),
                      child: Text(a, style: const TextStyle(fontSize: 32)),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel', style: TextStyle(color: Neutral.ink)),
        ),
        FilledButton(
          key: const ValueKey('profile_save'),
          onPressed: _name.text.trim().isEmpty ? null : _submit,
          child: const Text('Start'),
        ),
      ],
    );
  }
}
