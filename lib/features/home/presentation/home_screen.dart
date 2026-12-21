import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/game_controller.dart';
import '../../../core/art/character_painter.dart';
import '../../../core/art/palette.dart';
import '../../../core/art/scenes_more.dart';
import '../../../core/engine/enums.dart';
import '../../../ui/widgets/art_widgets.dart';
import '../../../ui/widgets/parental_gate.dart';
import '../../../ui/widgets/scene_stage.dart';
import '../../hotel_world/domain/game_engine.dart';
import '../../missions/data/mission_catalog.dart';
import '../../progression/data/properties.dart';

/// Title screen in front of the hotel.
class _Logo extends StatelessWidget {
  const _Logo();
  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontSize: 44,
      fontWeight: FontWeight.w900,
      letterSpacing: 2,
      height: 1,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          children: [
            Text(
              'MY HAPPY HOTEL',
              style: style.copyWith(
                foreground: Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 8
                  ..color = Palette.cream,
              ),
            ),
            Text(
              'MY HAPPY HOTEL',
              style: style.copyWith(color: Palette.accent),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          decoration: BoxDecoration(
            color: Palette.garden,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Palette.cream, width: 2),
          ),
          child: const Text(
            'LITTLE HOTEL MANAGER',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              letterSpacing: 3,
              color: Palette.cream,
            ),
          ),
        ),
      ],
    );
  }
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gs = ref.watch(gameProvider);
    final p = gs.progress;
    final prop = propertyById(gs.activePropertyId);
    final started = p.missionsCompleted > 0 || p.activeMissionId != null;
    final campaignDone = p.completedMissions
        .where((id) => campaignMissions.any((m) => m.missionId == id))
        .length;

    void play() {
      final c = ref.read(gameProvider.notifier);
      if (c.engine.activeMission == null) {
        final next = GameEngine.missions.nextCampaign(p);
        if (next != null) c.startMission(next.missionId);
      }
      context.go('/hotel/lobby');
    }

    return Scaffold(
      body: SceneStage(
        painter: ExteriorPainter(
          property: prop,
          level: gs.hotel.upgradeLevel(UpgradeTarget.exterior),
        ),
        pieces: [
          StagePiece.standing(
            const Offset(640, 860),
            const Size(170, 220),
            const CharacterView('milo_panda', pose: Pose.greeting, height: 220),
          ),
          StagePiece.standing(
            const Offset(960, 860),
            const Size(170, 220),
            const CharacterView(
              'bella_bunny',
              pose: Pose.happy,
              height: 220,
              flip: true,
            ),
          ),
          StagePiece.standing(
            const Offset(800, 700),
            const Size(120, 160),
            const CharacterView(
              'rosa_raccoon',
              pose: Pose.greeting,
              height: 160,
            ),
          ),
        ],
        overlay: [
          const Positioned(
            top: 10,
            left: 0,
            right: 0,
            child: Center(child: _Logo()),
          ),
          Positioned(
            top: 10,
            right: 10,
            child: PaperCard(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const GlyphIcon(Glyph.coin, size: 24),
                  Text(
                    ' ${p.coins}  ',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const GlyphIcon(Glyph.star, size: 24),
                  Text(
                    ' ${p.stars}  ',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const GlyphIcon(Glyph.trophy, size: 24),
                  Text(
                    ' $campaignDone/${campaignMissions.length}',
                    key: const Key('home_progress'),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 10,
            left: 10,
            child: Bouncy(
              key: const Key('home_settings'),
              semantics: 'Grown-ups settings',
              onTap: () async {
                if (await showParentalGate(context) && context.mounted) {
                  context.go('/settings');
                }
              },
              child: const GlyphIcon(Glyph.gear, size: 44),
            ),
          ),
          Positioned(
            left: 10,
            bottom: 10,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StoryButton(
                  key: const Key('btn_play'),
                  label: started ? 'Continue' : 'Play',
                  icon: const GlyphIcon(Glyph.play, size: 30),
                  onTap: play,
                ),
                const SizedBox(height: 8),
                StoryButton(
                  key: const Key('btn_missions'),
                  label: 'Missions',
                  compact: true,
                  color: Palette.yellow,
                  icon: const GlyphIcon(Glyph.book, size: 24),
                  onTap: () => context.go('/missions'),
                ),
              ],
            ),
          ),
          Positioned(
            right: 10,
            bottom: 10,
            child: Wrap(
              direction: Axis.vertical,
              spacing: 6,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                StoryButton(
                  key: const Key('btn_roleplay'),
                  label: 'Free play',
                  compact: true,
                  color: Palette.softGreen,
                  icon: const GlyphIcon(Glyph.people, size: 24),
                  onTap: () => context.go('/roleplay'),
                ),
                StoryButton(
                  key: const Key('btn_map'),
                  label: 'Hotel map',
                  compact: true,
                  color: Palette.sky,
                  icon: const GlyphIcon(Glyph.map, size: 24),
                  onTap: () => context.go('/map'),
                ),
                StoryButton(
                  key: const Key('btn_story'),
                  label: 'Holiday stories',
                  compact: true,
                  color: Palette.lavender,
                  icon: const GlyphIcon(Glyph.book, size: 24),
                  onTap: () => context.go('/story'),
                ),
                StoryButton(
                  key: const Key('btn_makeover'),
                  label: 'Makeover',
                  compact: true,
                  color: Palette.rose,
                  icon: const GlyphIcon(Glyph.paint, size: 24),
                  onTap: () => context.go('/makeover'),
                ),
                StoryButton(
                  key: const Key('btn_challenge'),
                  label: 'Challenges',
                  compact: true,
                  color: Palette.yellow,
                  icon: const GlyphIcon(Glyph.trophy, size: 24),
                  onTap: () => context.go('/challenge'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
