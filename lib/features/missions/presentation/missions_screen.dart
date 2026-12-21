import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/game_controller.dart';
import '../../../core/art/character_painter.dart';
import '../../../core/art/palette.dart';
import '../../../core/engine/items.dart';
import '../../../ui/shell/navigation.dart';
import '../../../ui/widgets/art_widgets.dart';
import '../../hotel_world/domain/game_engine.dart';
import '../../progression/domain/hotel_progress.dart';
import '../data/mission_catalog.dart';
import '../domain/hotel_mission.dart';

/// Campaign map of missions, Holiday Stories and Challenges.
class MissionsScreen extends ConsumerWidget {
  const MissionsScreen({super.key, this.kind = MissionKind.campaign});
  final MissionKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(gameProvider).progress;
    final list = switch (kind) {
      MissionKind.campaign => campaignMissions,
      MissionKind.story => storyMissions,
      MissionKind.challenge => challengeMissions,
    };
    final title = switch (kind) {
      MissionKind.campaign => 'Hotel Manager missions',
      MissionKind.story => 'Holiday stories',
      MissionKind.challenge => 'Hotel challenges',
    };
    return Scaffold(
      backgroundColor: Palette.paper,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Bouncy(
                    key: const Key('missions_home'),
                    semantics: 'Home',
                    onTap: () => context.go('/'),
                    child: const GlyphIcon(Glyph.home, size: 40),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Palette.ink,
                      ),
                    ),
                  ),
                  for (final k in MissionKind.values)
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: ChoiceChip(
                        label: Text(switch (k) {
                          MissionKind.campaign => 'Missions',
                          MissionKind.story => 'Stories',
                          MissionKind.challenge => 'Challenges',
                        }),
                        selected: k == kind,
                        selectedColor: Palette.yellow,
                        onSelected: (_) => context.go(switch (k) {
                          MissionKind.campaign => '/missions',
                          MissionKind.story => '/story',
                          MissionKind.challenge => '/challenge',
                        }),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: kind == MissionKind.campaign
                  ? ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      children: [
                        for (
                          var band = 0;
                          band < (list.length / 10).ceil();
                          band++
                        ) ...[
                          Padding(
                            padding: const EdgeInsets.only(top: 6, bottom: 4),
                            child: Text(
                              list[band * 10].band,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: Palette.accent,
                              ),
                            ),
                          ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final m in list.skip(band * 10).take(10))
                                _MissionBadge(mission: m, progress: p),
                            ],
                          ),
                        ],
                        const SizedBox(height: 12),
                      ],
                    )
                  : ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.all(8),
                      children: [
                        for (final m in list)
                          _StoryCard(mission: m, progress: p),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MissionBadge extends StatelessWidget {
  const _MissionBadge({required this.mission, required this.progress});
  final HotelMission mission;
  final HotelProgress progress;
  @override
  Widget build(BuildContext context) {
    final done = progress.completedMissions.contains(mission.missionId);
    final unlocked = GameEngine.missions.isUnlocked(progress, mission);
    final active = progress.activeMissionId == mission.missionId;
    return Bouncy(
      key: Key('mission_${mission.missionId}'),
      semantics: 'Mission ${mission.number}: ${mission.title}',
      onTap: unlocked ? () => showMissionDetail(context, mission) : null,
      enabled: unlocked,
      child: Container(
        width: 112,
        height: 92,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: active
              ? Palette.yellow
              : done
              ? Palette.softGreen
              : unlocked
              ? Palette.cream
              : Palette.wall,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active ? Palette.gold : Palette.wood,
            width: active ? 3 : 2,
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  '${mission.number}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Palette.ink,
                  ),
                ),
                const Spacer(),
                if (done)
                  const GlyphIcon(Glyph.star, size: 22)
                else if (!unlocked)
                  const GlyphIcon(Glyph.lock, size: 20)
                else
                  ItemIcon(facilityIcon(mission.location), size: 26),
              ],
            ),
            Expanded(
              child: Center(
                child: Text(
                  mission.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Palette.ink,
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

class _StoryCard extends StatelessWidget {
  const _StoryCard({required this.mission, required this.progress});
  final HotelMission mission;
  final HotelProgress progress;
  @override
  Widget build(BuildContext context) {
    final done = progress.completedMissions.contains(mission.missionId);
    final unlocked = GameEngine.missions.isUnlocked(progress, mission);
    final best = progress.challengeBest[mission.missionId];
    return Container(
      width: 240,
      margin: const EdgeInsets.only(right: 8),
      child: Bouncy(
        key: Key('mission_${mission.missionId}'),
        semantics: mission.title,
        enabled: unlocked,
        onTap: unlocked ? () => showMissionDetail(context, mission) : null,
        child: PaperCard(
          color: done ? Palette.softGreen : Palette.cream,
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Center(
                  child: CharacterView(
                    _storyHero(mission),
                    pose: unlocked ? Pose.happy : Pose.sleeping,
                    height: 120,
                    animate: unlocked,
                  ),
                ),
              ),
              Text(
                mission.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: Palette.ink,
                ),
              ),
              Text(
                facilityLabel(mission.location),
                style: const TextStyle(fontSize: 12.5, color: Palette.inkSoft),
              ),
              if (!unlocked)
                Text(
                  'Opens after ${mission.requiresMissions} missions',
                  style: const TextStyle(fontSize: 12.5),
                ),
              if (best != null)
                Text(
                  'Best: ${best ~/ 60}:${(best % 60).toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              if (done)
                const Row(
                  children: [
                    GlyphIcon(Glyph.star, size: 18),
                    Text(
                      ' Done!',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

String _storyHero(HotelMission m) {
  final t = m.title.toLowerCase();
  for (final e in const {
    'panda': 'milo_panda',
    'bella': 'bella_bunny',
    'coco': 'coco_cat',
    'ollie': 'ollie_puppy',
    'ruby': 'ruby_fox',
    'leo': 'leo_lion',
    'kiki': 'kiki_penguin',
    'tutu': 'tutu_turtle',
    'nino': 'nino_mouse',
    'poppy': 'poppy_bear',
  }.entries) {
    if (t.contains(e.key)) return e.value;
  }
  return 'rosa_raccoon';
}

Future<void> showMissionDetail(BuildContext context, HotelMission m) =>
    showDialog<void>(
      context: context,
      builder: (_) => _MissionDetail(mission: m),
    );

class _MissionDetail extends ConsumerStatefulWidget {
  const _MissionDetail({required this.mission});
  final HotelMission mission;
  @override
  ConsumerState<_MissionDetail> createState() => _MissionDetailState();
}

class _MissionDetailState extends ConsumerState<_MissionDetail> {
  int _page = 0;

  List<String> get _pages => [
    if (widget.mission.intro.isNotEmpty) widget.mission.intro,
    ...widget.mission.story,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _narrate());
  }

  void _narrate() {
    if (!mounted || _pages.isEmpty) return;
    ref.read(audioProvider).say(_pages[_page]);
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.mission;
    final p = ref.watch(gameProvider).progress;
    final done = p.completedMissions.contains(m.missionId);
    final pages = _pages;
    return Dialog(
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: PaperCard(
          color: Palette.paper,
          border: Palette.wood,
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        m.kind == MissionKind.campaign
                            ? '${m.number}. ${m.title}'
                            : m.title,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          color: Palette.ink,
                        ),
                      ),
                    ),
                    Bouncy(
                      semantics: 'Close',
                      onTap: () => Navigator.of(context).pop(),
                      child: const GlyphIcon(Glyph.back, size: 32),
                    ),
                  ],
                ),
                Text(
                  facilityLabel(m.location),
                  style: const TextStyle(
                    color: Palette.inkSoft,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (pages.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  PaperCard(
                    color: Palette.cream,
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        if (pages.length > 1)
                          Bouncy(
                            semantics: 'Previous page',
                            enabled: _page > 0,
                            onTap: () => setState(() {
                              _page--;
                              _narrate();
                            }),
                            child: const GlyphIcon(Glyph.back, size: 28),
                          ),
                        Expanded(
                          child: Text(
                            pages[_page],
                            key: const Key('story_page'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Palette.ink,
                            ),
                          ),
                        ),
                        if (pages.length > 1)
                          Bouncy(
                            key: const Key('story_next'),
                            semantics: 'Next page',
                            enabled: _page < pages.length - 1,
                            onTap: () => setState(() {
                              _page++;
                              _narrate();
                            }),
                            child: const RotatedBox(
                              quarterTurns: 2,
                              child: GlyphIcon(Glyph.back, size: 28),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                for (final o in m.objectives)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Row(
                      children: [
                        const GlyphIcon(
                          Glyph.play,
                          size: 18,
                          color: Palette.accent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${o.type.label} × ${o.count}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const GlyphIcon(Glyph.coin, size: 24),
                    Text(
                      ' ${m.reward.coins}   ',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const GlyphIcon(Glyph.star, size: 24),
                    Text(
                      ' ${m.reward.stars}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (done)
                      const Text(
                        '   (played before)',
                        style: TextStyle(color: Palette.inkSoft),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: StoryButton(
                    key: const Key('btn_start_mission'),
                    label: done ? 'Play again' : "Let's go!",
                    icon: const GlyphIcon(Glyph.play, size: 26),
                    onTap: () {
                      final ok = ref
                          .read(gameProvider.notifier)
                          .startMission(m.missionId);
                      if (!ok) return;
                      Navigator.of(context).pop();
                      final engine = ref.read(gameProvider.notifier).engine;
                      final cur = engine.activeMission;
                      if (cur == null) {
                        context.go('/hotel/lobby');
                      } else {
                        final i = GameEngine.missions
                            .currentObjective(engine.progress, cur)
                            .clamp(0, cur.objectives.length - 1);
                        context.go(routeForObjective(cur.objectives[i], cur));
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
