import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/game_controller.dart';
import '../../../core/art/character_painter.dart';
import '../../../core/art/palette.dart';
import '../../../core/art/scenes_more.dart';
import '../../../ui/widgets/art_widgets.dart';
import '../../../ui/widgets/scene_stage.dart';
import '../../guests/data/characters.dart';
import '../../progression/data/properties.dart';

/// Free Roleplay: no goals. Choose who visits and play anywhere.
class RoleplayScreen extends ConsumerWidget {
  const RoleplayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gs = ref.watch(gameProvider);
    return Scaffold(
      body: SceneStage(
        painter: ExteriorPainter(
          property: propertyById(gs.activePropertyId),
          level: 1,
        ),
        overlay: [
          Positioned(
            left: 10,
            top: 10,
            child: Bouncy(
              key: const Key('roleplay_home'),
              semantics: 'Home',
              onTap: () => context.go('/'),
              child: const GlyphIcon(Glyph.home, size: 46),
            ),
          ),
          Positioned.fill(
            top: 60,
            child: Center(
              child: PaperCard(
                color: Palette.paper.withValues(alpha: .96),
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Who is coming to stay?',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Palette.ink,
                      ),
                    ),
                    const Text(
                      'Tap a friend to invite them. Then play anywhere you like!',
                      style: TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 130,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        shrinkWrap: true,
                        children: [
                          for (final id in mainGuests)
                            Bouncy(
                              key: Key('invite_$id'),
                              semantics: characters[id]!.name,
                              onTap: () {
                                final c = ref.read(gameProvider.notifier);
                                c.abandonMission();
                                if (ref.act(
                                  (e) => e.inviteGuest(characterId: id),
                                )) {
                                  context.go('/hotel/lobby');
                                }
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: Column(
                                  children: [
                                    CharacterView(
                                      id,
                                      pose: Pose.greeting,
                                      height: 104,
                                    ),
                                    Text(
                                      shortName(id),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    StoryButton(
                      key: const Key('btn_free_explore'),
                      label: 'Just explore the hotel',
                      color: Palette.softGreen,
                      icon: const GlyphIcon(Glyph.map, size: 24),
                      onTap: () {
                        ref.read(gameProvider.notifier).abandonMission();
                        context.go('/map');
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
