import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/game_controller.dart';
import '../../core/art/character_painter.dart';
import '../../core/art/palette.dart';
import '../../core/engine/enums.dart';
import '../../features/hotel_world/domain/game_engine.dart';
import '../../features/hotel_world/domain/game_state.dart';
import '../../features/progression/data/properties.dart';
import '../../features/progression/domain/hotel_progress.dart';
import '../widgets/art_widgets.dart';
import '../widgets/parental_gate.dart';
import 'navigation.dart';

/// Frame around every hotel screen: stats on top, guests on the left, the
/// mission card floating top-right, areas + Good night at the bottom.
class GameShell extends ConsumerStatefulWidget {
  const GameShell({super.key, required this.child, required this.location});
  final Widget child;
  final String location;

  @override
  ConsumerState<GameShell> createState() => _GameShellState();
}

class _GameShellState extends ConsumerState<GameShell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _night = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void dispose() {
    _night.dispose();
    super.dispose();
  }

  Future<void> _goodNight() async {
    if (_night.isAnimating) return;
    await _night.forward(from: 0);
    ref.read(gameProvider.notifier).goodNight();
    await _night.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final gs = ref.watch(gameProvider);
    return Scaffold(
      backgroundColor: Palette.paper,
      body: Stack(
        children: [
          SafeArea(
            child: LayoutBuilder(
              builder: (context, c) {
                // Phones in landscape are short: move the area bar to the right.
                final compact = c.maxHeight < 520;
                final content = Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(child: widget.child),
                      Positioned(
                        top: 6,
                        right: 6,
                        child: MissionChip(state: gs),
                      ),
                    ],
                  ),
                );
                final bar = _AreaBar(
                  state: gs,
                  location: widget.location,
                  onGoodNight: _goodNight,
                  vertical: compact,
                );
                return Column(
                  children: [
                    _TopBar(state: gs, compact: compact),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _GuestRail(state: gs, compact: compact),
                          content,
                          if (compact) bar,
                        ],
                      ),
                    ),
                    if (!compact) bar,
                  ],
                );
              },
            ),
          ),
          // Good-night fade: a sleepy purple wash with a moon.
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _night,
              builder: (_, _) => _night.value == 0
                  ? const SizedBox.shrink()
                  : Container(
                      color: Palette.night.withValues(
                        alpha: .85 * Curves.easeInOut.transform(_night.value),
                      ),
                      alignment: Alignment.center,
                      child: Opacity(
                        opacity: _night.value,
                        child: const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GlyphIcon(Glyph.moon, size: 120),
                            Text(
                              'Good night, hotel!',
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                color: Palette.cream,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar({required this.state, this.compact = false});
  final GameState state;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = state.progress;
    final prop = propertyById(state.activePropertyId);
    return Container(
      height: compact ? 42 : 50,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: const BoxDecoration(
        color: Palette.wall,
        border: Border(bottom: BorderSide(color: Palette.wood, width: 2)),
      ),
      child: Row(
        children: [
          Bouncy(
            semantics: 'Home',
            onTap: () => context.go('/'),
            child: const GlyphIcon(Glyph.home, size: 38),
          ),
          const SizedBox(width: 6),
          Bouncy(
            semantics: 'Hotel map',
            onTap: () => context.go('/map'),
            child: const GlyphIcon(Glyph.map, size: 36),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              '${prop.name} · Day ${state.hotel.day}',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Palette.ink,
              ),
            ),
          ),
          const SizedBox(width: 10),
          _Stat(
            glyph: Glyph.coin,
            value: '${p.coins}',
            key: const Key('stat_coins'),
          ),
          _Stat(
            glyph: Glyph.star,
            value: '${p.stars}',
            key: const Key('stat_stars'),
          ),
          Row(
            children: [
              for (var i = 0; i < 5; i++)
                GlyphIcon(
                  Glyph.heart,
                  size: 18,
                  color: i < p.hotelRating ? Palette.accent : Palette.wall,
                ),
            ],
          ),
          const SizedBox(width: 8),
          const _ChallengeClock(),
          Bouncy(
            semantics: 'Missions',
            onTap: () => context.go('/missions'),
            child: const GlyphIcon(Glyph.book, size: 36),
          ),
          const SizedBox(width: 6),
          Bouncy(
            key: const Key('shell_settings'),
            semantics: 'Grown-ups settings',
            onTap: () async {
              if (await showParentalGate(context) && context.mounted) {
                context.go('/settings');
              }
            },
            child: const GlyphIcon(Glyph.gear, size: 32),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({super.key, required this.glyph, required this.value});
  final Glyph glyph;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 10),
    child: Row(
      children: [
        GlyphIcon(glyph, size: 26),
        const SizedBox(width: 3),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
          child: Text(
            value,
            key: ValueKey(value),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Palette.ink,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Left: who is waiting (arrivals, check-outs) and today's open jobs.
class _GuestRail extends StatelessWidget {
  const _GuestRail({required this.state, this.compact = false});
  final GameState state;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final h = state.hotel;
    final arrivals = h.arrivalsQueue;
    final leaving = h.checkoutQueue;
    return Container(
      width: compact ? 66 : 84,
      decoration: BoxDecoration(
        color: Palette.softGreen.withValues(alpha: .55),
        border: const Border(
          right: BorderSide(color: Palette.garden, width: 2),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 6),
        children: [
          _RailHeader(label: 'Hello', count: arrivals.length),
          for (final g in arrivals)
            _RailGuest(
              key: Key('rail_${g.guestId}'),
              characterId: g.characterId,
              pose: Pose.waiting,
              onTap: () => context.go('/hotel/lobby?guest=${g.guestId}'),
            ),
          if (leaving.isNotEmpty)
            _RailHeader(label: 'Bye', count: leaving.length),
          for (final g in leaving)
            _RailGuest(
              key: Key('rail_${g.guestId}'),
              characterId: g.characterId,
              pose: Pose.checkingOut,
              onTap: () => context.go('/hotel/lobby?guest=${g.guestId}'),
            ),
          const Divider(color: Palette.garden),
          _RailHeader(label: 'Jobs', count: h.openTasks.length),
          for (final t in h.openTasks.take(8))
            Bouncy(
              semantics: t.taskType.name,
              onTap: () => context.go(
                routeForTask(
                  t.taskType,
                  roomId: t.roomId,
                  facility: t.facilityId,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Column(
                  children: [
                    ItemIcon(_taskIcon(t.taskType), size: 34),
                    if (t.roomId != null)
                      Text(
                        h.room(t.roomId!)?.roomNumber.toString() ?? '',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

ItemType _taskIcon(TaskType t) => switch (t) {
  TaskType.checkIn => ItemType.key,
  TaskType.luggage => ItemType.suitcase,
  TaskType.housekeeping => ItemType.broom,
  TaskType.inspection => ItemType.flower,
  TaskType.roomService => ItemType.breakfastTray,
  TaskType.restaurantOrder => ItemType.pancakes,
  TaskType.buffet => ItemType.bread,
  TaskType.dishes => ItemType.dirtyPlate,
  TaskType.facilityChore => ItemType.sponge,
  TaskType.laundry => ItemType.dirtyTowel,
  TaskType.maintenance => ItemType.spanner,
  TaskType.checkout => ItemType.suitcase,
};

class _RailHeader extends StatelessWidget {
  const _RailHeader({required this.label, required this.count});
  final String label;
  final int count;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: Palette.ink,
          ),
        ),
        const SizedBox(width: 3),
        CountBadge(count),
      ],
    ),
  );
}

class _RailGuest extends StatelessWidget {
  const _RailGuest({
    super.key,
    required this.characterId,
    required this.pose,
    required this.onTap,
  });
  final String characterId;
  final Pose pose;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Bouncy(
    onTap: onTap,
    semantics: 'Guest',
    child: Center(
      child: CharacterView(characterId, pose: pose, height: 56, animate: false),
    ),
  );
}

class _AreaBar extends StatelessWidget {
  const _AreaBar({
    required this.state,
    required this.location,
    required this.onGoodNight,
    this.vertical = false,
  });
  final GameState state;
  final String location;
  final VoidCallback onGoodNight;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final h = state.hotel;
    final counts = <Department, int>{};
    for (final t in h.openTasks) {
      counts[t.department] = (counts[t.department] ?? 0) + 1;
    }
    final buttons = <Widget>[
      for (final a in areas)
        if (a.open(h))
          _AreaButton(
            key: Key('area_${a.id}'),
            area: a,
            selected: location.startsWith(a.route),
            badge: a.departments.fold(0, (s, d) => s + (counts[d] ?? 0)),
          )
        else
          _LockedArea(
            area: a,
            after: a.facility == null ? 0 : _unlockAt(a.facility!),
          ),
      _ShortcutButton(
        label: 'Helpers',
        glyph: Glyph.people,
        route: '/hotel/staff',
        selected: location.startsWith('/hotel/staff'),
      ),
      _ShortcutButton(
        label: 'Upgrade',
        glyph: Glyph.star,
        route: '/hotel/upgrades',
        selected: location.startsWith('/hotel/upgrades'),
      ),
      _ShortcutButton(
        label: 'Hotels',
        glyph: Glyph.home,
        route: '/hotel/properties',
        selected: location.startsWith('/hotel/properties'),
      ),
    ];
    if (vertical) {
      return Container(
        width: 78,
        decoration: const BoxDecoration(
          color: Palette.wall,
          border: Border(left: BorderSide(color: Palette.wood, width: 2)),
        ),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 4),
                children: [
                  for (final b in buttons) SizedBox(height: 62, child: b),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(4),
              child: Bouncy(
                key: const Key('good_night'),
                semantics: 'Good night',
                onTap: onGoodNight,
                child: Container(
                  width: 66,
                  height: 54,
                  decoration: BoxDecoration(
                    color: Palette.lavender,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Palette.pencil(Palette.lavender),
                      width: 2,
                    ),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GlyphIcon(Glyph.moon, size: 28),
                      Text(
                        'Night',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: Palette.ink,
                        ),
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
    return Container(
      height: 72,
      decoration: const BoxDecoration(
        color: Palette.wall,
        border: Border(top: BorderSide(color: Palette.wood, width: 2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              children: buttons,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: StoryButton(
              key: const Key('good_night'),
              label: 'Good night',
              color: Palette.lavender,
              compact: true,
              icon: const GlyphIcon(Glyph.moon, size: 26),
              onTap: onGoodNight,
            ),
          ),
        ],
      ),
    );
  }

  int _unlockAt(FacilityId f) => facilityUnlocks[f] ?? 0;
}

class _AreaButton extends StatelessWidget {
  const _AreaButton({
    super.key,
    required this.area,
    required this.selected,
    required this.badge,
  });
  final Area area;
  final bool selected;
  final int badge;
  @override
  Widget build(BuildContext context) => Bouncy(
    semantics: area.label,
    onTap: () => context.go(area.route),
    child: Container(
      width: 70,
      margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
      decoration: BoxDecoration(
        color: selected ? Palette.yellow : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ItemIcon(area.icon, size: 36),
              Text(
                area.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: Palette.ink,
                ),
              ),
            ],
          ),
          Positioned(right: 2, top: 0, child: CountBadge(badge)),
        ],
      ),
    ),
  );
}

class _LockedArea extends StatelessWidget {
  const _LockedArea({required this.area, required this.after});
  final Area area;
  final int after;
  @override
  Widget build(BuildContext context) => Tooltip(
    message: 'Opens after $after missions',
    child: SizedBox(
      width: 62,
      child: Opacity(
        opacity: .5,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                ItemIcon(area.icon, size: 30, dim: true),
                const GlyphIcon(Glyph.lock, size: 22),
              ],
            ),
            Text(
              area.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: Palette.ink),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ShortcutButton extends StatelessWidget {
  const _ShortcutButton({
    required this.label,
    required this.glyph,
    required this.route,
    required this.selected,
  });
  final String label;
  final Glyph glyph;
  final String route;
  final bool selected;
  @override
  Widget build(BuildContext context) => Bouncy(
    semantics: label,
    onTap: () => context.go(route),
    child: Container(
      width: 66,
      margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
      decoration: BoxDecoration(
        color: selected ? Palette.yellow : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GlyphIcon(glyph, size: 34),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: Palette.ink,
            ),
          ),
        ],
      ),
    ),
  );
}

/// The current mission objective; tap to go to where it happens.
class MissionChip extends ConsumerWidget {
  const MissionChip({super.key, required this.state});
  final GameState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.read(gameProvider.notifier).engine;
    final m = engine.activeMission;
    if (m == null) {
      final next = GameEngine.missions.nextCampaign(state.progress);
      if (next == null) return const SizedBox.shrink();
      return Bouncy(
        semantics: 'Start mission',
        onTap: () {
          ref.read(gameProvider.notifier).startMission(next.missionId);
        },
        child: PaperCard(
          color: Palette.yellow,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const GlyphIcon(Glyph.play, size: 20, color: Palette.accent),
              const SizedBox(width: 4),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 180),
                child: Text(
                  'Mission ${next.number}: ${next.title}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    final p = state.progress;
    final cur = GameEngine.missions.currentObjective(p, m);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 230),
      child: PaperCard(
        key: const Key('mission_chip'),
        color: Palette.cream.withValues(alpha: .95),
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              m.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: Palette.ink,
              ),
            ),
            for (var i = 0; i < m.objectives.length; i++)
              Bouncy(
                semantics: m.objectives[i].type.label,
                onTap: () => context.go(routeForObjective(m.objectives[i], m)),
                child: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GlyphIcon(
                        GameEngine.missions.progressOf(p, i) >=
                                m.objectives[i].count
                            ? Glyph.check
                            : Glyph.play,
                        size: 18,
                        color:
                            GameEngine.missions.progressOf(p, i) >=
                                m.objectives[i].count
                            ? null
                            : (i == cur ? Palette.accent : Palette.inkSoft),
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          '${m.objectives[i].type.label} ${GameEngine.missions.progressOf(p, i).clamp(0, m.objectives[i].count)}/${m.objectives[i].count}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: i == cur
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: Palette.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Relaxed stopwatch, only for Challenges and only if a grown-up enabled it.
class _ChallengeClock extends ConsumerStatefulWidget {
  const _ChallengeClock();
  @override
  ConsumerState<_ChallengeClock> createState() => _ChallengeClockState();
}

class _ChallengeClockState extends ConsumerState<_ChallengeClock> {
  Timer? _t;
  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted &&
          ref.read(gameProvider.notifier).challengeStartedAt != null) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final show = ref.watch(
      gameProvider.select((g) => g.settings.challengeTimer),
    );
    final start = ref.read(gameProvider.notifier).challengeStartedAt;
    if (!show || start == null) return const SizedBox.shrink();
    final s = DateTime.now().difference(start).inSeconds;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Text(
        '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}',
        key: const Key('challenge_clock'),
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w900,
          color: Palette.inkSoft,
        ),
      ),
    );
  }
}
