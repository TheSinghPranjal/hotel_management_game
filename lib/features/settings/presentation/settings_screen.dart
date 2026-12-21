import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/game_controller.dart';
import '../../../core/art/palette.dart';
import '../../../ui/widgets/art_widgets.dart';

/// Grown-ups area (reached through the parental gate).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(gameProvider.select((g) => g.settings));
    final c = ref.read(gameProvider.notifier);
    Widget toggle(
      String key,
      String label,
      String sub,
      bool v,
      ValueChanged<bool> on,
    ) => SwitchListTile(
      key: Key(key),
      title: Text(
        label,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: Palette.ink,
        ),
      ),
      subtitle: Text(sub),
      value: v,
      activeThumbColor: Palette.garden,
      onChanged: on,
    );
    return Scaffold(
      backgroundColor: Palette.paper,
      body: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  Row(
                    children: [
                      Bouncy(
                        key: const Key('settings_home'),
                        semantics: 'Home',
                        onTap: () => context.go('/'),
                        child: const GlyphIcon(Glyph.home, size: 40),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Grown-ups settings',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Palette.ink,
                        ),
                      ),
                    ],
                  ),
                  toggle(
                    'set_master',
                    'Mute everything',
                    'Turns all sound off',
                    s.masterMute,
                    (v) => c.updateSettings(s.copyWith(masterMute: v)),
                  ),
                  toggle(
                    'set_music',
                    'Music',
                    'Gentle background music',
                    s.music,
                    (v) => c.updateSettings(s.copyWith(music: v)),
                  ),
                  toggle(
                    'set_sfx',
                    'Sound effects',
                    'Bells, splashes and sparkles',
                    s.sfx,
                    (v) => c.updateSettings(s.copyWith(sfx: v)),
                  ),
                  toggle(
                    'set_voice',
                    'Read aloud',
                    'Speaks hints and stories',
                    s.voice,
                    (v) => c.updateSettings(s.copyWith(voice: v)),
                  ),
                  toggle(
                    'set_staff',
                    'Helpers work by themselves',
                    'Hired staff do simple jobs now and then',
                    s.staffAutomation,
                    (v) => c.updateSettings(s.copyWith(staffAutomation: v)),
                  ),
                  toggle(
                    'set_timer',
                    'Show a stopwatch in Challenges',
                    'Off by default. There is never a time limit.',
                    s.challengeTimer,
                    (v) => c.updateSettings(s.copyWith(challengeTimer: v)),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: StoryButton(
                      key: const Key('btn_reset'),
                      label: 'Start a brand-new hotel',
                      compact: true,
                      color: Palette.rose,
                      onTap: () async {
                        final yes = await showDialog<bool>(
                          context: context,
                          builder: (d) => AlertDialog(
                            title: const Text('Start again?'),
                            content: const Text(
                              'All hotel progress on this device will be cleared.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(d, false),
                                child: const Text('Keep my hotel'),
                              ),
                              TextButton(
                                key: const Key('confirm_reset'),
                                onPressed: () => Navigator.pop(d, true),
                                child: const Text('Start again'),
                              ),
                            ],
                          ),
                        );
                        if (yes == true) await c.resetGame();
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(
              width: 300,
              child: Padding(
                padding: EdgeInsets.all(12),
                child: PaperCard(
                  child: Text(
                    'About My Happy Hotel\n\n'
                    '• Works completely offline.\n'
                    '• No ads, no purchases, no chat.\n'
                    '• No personal data is collected; progress is saved only on this device.\n'
                    '• No time limits — children play at their own pace.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Palette.ink,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
