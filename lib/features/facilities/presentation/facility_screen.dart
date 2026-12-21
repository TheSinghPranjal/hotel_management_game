import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/game_controller.dart';
import '../../../core/art/character_painter.dart';
import '../../../core/art/palette.dart';
import '../../../core/art/scenes.dart';
import '../../../core/art/scenes_more.dart';
import '../../../core/audio/audio_manager.dart';
import '../../../core/engine/enums.dart';
import '../../../core/engine/items.dart';
import '../../../ui/widgets/art_widgets.dart';
import '../../../ui/widgets/scene_stage.dart';
import '../../guests/domain/entities/guest.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../../progression/data/properties.dart';
import '../data/chore_catalog.dart';
import 'chore_board.dart';

/// Pool, spa, playroom, garden, rooftop (and lobby chores): pick a job,
/// then tap or drop items on the glowing spots.
class FacilityScreen extends ConsumerStatefulWidget {
  const FacilityScreen({super.key, required this.facility});
  final FacilityId facility;
  @override
  ConsumerState<FacilityScreen> createState() => _FacilityScreenState();
}

class _FacilityScreenState extends ConsumerState<FacilityScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _water;
  final Map<int, int> _taps = {};
  String? _tapsFor;

  @override
  void initState() {
    super.initState();
    _water = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    if (widget.facility == FacilityId.pool) _water.repeat();
  }

  @override
  void dispose() {
    _water.dispose();
    super.dispose();
  }

  CustomPainter _painter(HotelState h, Scenery scenery) =>
      switch (widget.facility) {
        FacilityId.pool => PoolPainter(
          level: h.upgradeLevel(UpgradeTarget.pool),
          scenery: scenery,
        ),
        FacilityId.spa => SpaPainter(level: h.upgradeLevel(UpgradeTarget.spa)),
        FacilityId.playroom => PlayroomPainter(
          level: h.upgradeLevel(UpgradeTarget.playroom),
        ),
        FacilityId.garden => GardenPainter(
          level: h.upgradeLevel(UpgradeTarget.garden),
          scenery: scenery,
        ),
        FacilityId.rooftop => const RooftopPainter(),
        _ => LobbyPainter(level: h.upgradeLevel(UpgradeTarget.reception)),
      };

  /// Guests enjoying the place (roleplay life; never part of the rules).
  List<StagePiece> _visitors(List<Guest> guests) {
    final f = widget.facility;
    final out = <StagePiece>[];
    for (var i = 0; i < guests.length && i < 3; i++) {
      final g = guests[i];
      final (Offset foot, Pose pose, double h) = switch (f) {
        FacilityId.pool => (Offset(560.0 + i * 260, 600), Pose.swimming, 170),
        FacilityId.spa => (Offset(760.0 + i * 220, 700), Pose.sitting, 200),
        FacilityId.playroom => (Offset(700.0 + i * 200, 820), Pose.happy, 190),
        FacilityId.rooftop => (
          Offset(600.0 + i * 260, 820),
          Pose.celebrating,
          210,
        ),
        _ => (Offset(560.0 + i * 280, 820), Pose.idle, 210),
      };
      out.add(
        StagePiece.standing(
          foot,
          Size(h * .8, h),
          IgnorePointer(
            child: CharacterView(
              g.characterId,
              pose: pose,
              height: h,
              flip: i.isOdd,
            ),
          ),
        ),
      );
    }
    if (f == FacilityId.pool) {
      // The pool always has a grown-up watching from the lifeguard chair.
      out.add(
        StagePiece.standing(
          const Offset(1330, 380),
          const Size(150, 190),
          const IgnorePointer(
            child: CharacterView('fin_otter', pose: Pose.idle, height: 190),
          ),
        ),
      );
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final gs = ref.watch(gameProvider);
    final h = gs.hotel;
    final f = h.facilities[widget.facility];
    final prop = propertyById(gs.activePropertyId);
    if (f == null || !f.unlocked) {
      return const Center(
        child: PaperCard(
          child: Text(
            'This place opens later!',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
        ),
      );
    }
    final active = f.activeChore;
    final def = active == null ? null : choreById(active.choreId);
    if (_tapsFor != active?.choreId) {
      _taps.clear();
      _tapsFor = active?.choreId;
    }
    final visitors = h.guests
        .where(
          (g) =>
              g.guestStatus == GuestStatus.inRoom ||
              g.guestStatus == GuestStatus.visiting,
        )
        .toList();

    return SceneStage(
      painter: _painter(h, prop.scenery),
      foreground: widget.facility == FacilityId.pool
          ? WaterPainter(_water)
          : null,
      pieces: [
        ..._visitors(visitors),
        if (def != null)
          ...chorePieces(
            targets: def.targets,
            done: active!.doneTargets,
            taps: _taps,
            onTap: (i) {
              final need = def.targets[i].taps;
              final n = (_taps[i] ?? 0) + 1;
              if (n < need) {
                setState(() => _taps[i] = n);
                ref.read(audioProvider).play(Sfx.pop);
              } else {
                ref.act((e) => e.applyChore(widget.facility, i));
              }
            },
            onDrop: (i, item) =>
                ref.act((e) => e.applyChore(widget.facility, i, item: item)),
          ),
      ],
      overlay: [
        Positioned(
          left: 8,
          top: 8,
          width: 210,
          bottom: 8,
          child: Align(
            alignment: Alignment.topLeft,
            child: SingleChildScrollView(
              child: _ChoreList(
                facility: widget.facility,
                activeId: active?.choreId,
                done: active?.doneTargets.length ?? 0,
                hotel: h,
              ),
            ),
          ),
        ),
        if (def != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 8,
            child: Center(child: ToolTray(items: def.trayItems)),
          ),
      ],
    );
  }
}

class _ChoreList extends ConsumerStatefulWidget {
  const _ChoreList({
    required this.facility,
    required this.activeId,
    required this.done,
    required this.hotel,
  });
  final FacilityId facility;
  final String? activeId;
  final int done;
  final HotelState hotel;

  @override
  ConsumerState<_ChoreList> createState() => _ChoreListState();
}

class _ChoreListState extends ConsumerState<_ChoreList> {
  bool _expanded = false;

  @override
  void didUpdateWidget(_ChoreList old) {
    super.didUpdateWidget(old);
    // Picking a new job folds the list away again on small screens.
    if (old.activeId != widget.activeId) _expanded = false;
  }

  @override
  Widget build(BuildContext context) {
    final facility = widget.facility;
    final activeId = widget.activeId;
    final done = widget.done;
    final f = widget.hotel.facilities[facility]!;
    // Short screens: show only the job being done, with a button for the rest.
    final short = MediaQuery.sizeOf(context).height < 500;
    final all = choresFor(facility);
    final folded = short && activeId != null && !_expanded;
    final chores = folded ? all.where((c) => c.id == activeId).toList() : all;
    return PaperCard(
      padding: const EdgeInsets.all(8),
      color: Palette.cream.withValues(alpha: .95),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            facilityLabel(facility),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: Palette.ink,
            ),
          ),
          Row(
            children: [
              const Text(
                'Sparkle ',
                style: TextStyle(fontSize: 12, color: Palette.inkSoft),
              ),
              Expanded(
                child: LinearProgressIndicator(
                  value: (f.condition / 100).clamp(0, 1),
                  color: Palette.garden,
                  backgroundColor: Palette.wall,
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final c in chores)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Bouncy(
                key: Key('chore_${c.id}'),
                semantics: c.title,
                onTap: c.id == activeId
                    ? null
                    : () => ref.act((e) => e.startChore(facility, c.id)),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: c.id == activeId
                        ? Palette.yellow
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: c.id == activeId ? Palette.gold : Palette.wall,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      ItemIcon(c.icon, size: 30),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          c.title,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: Palette.ink,
                          ),
                        ),
                      ),
                      if (c.id == activeId)
                        ProgressPips(
                          done: done,
                          total: c.targets.length,
                          size: 9,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          if (folded)
            Bouncy(
              key: const Key('chores_more'),
              semantics: 'More jobs',
              onTap: () => setState(() => _expanded = true),
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Text(
                  'More jobs…',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: Palette.rose,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
