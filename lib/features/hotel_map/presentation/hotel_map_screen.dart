import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/game_controller.dart';
import '../../../core/art/palette.dart';
import '../../../core/art/scenes_more.dart';
import '../../../core/engine/enums.dart';
import '../../../core/engine/items.dart';
import '../../../ui/shell/navigation.dart';
import '../../../ui/widgets/art_widgets.dart';
import '../../../ui/widgets/scene_stage.dart';
import '../../hotel_world/domain/game_engine.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../../housekeeping/presentation/mess_widgets.dart';
import '../../progression/data/properties.dart';

/// (label, route, facility that must be open)
const Map<String, (String, String, FacilityId?)> mapTargets = {
  'lobby': ('Reception', '/hotel/lobby', null),
  'floor1': ('Rooms · Floor 1', '/hotel/floors?floor=1', null),
  'floor2': ('Rooms · Floor 2', '/hotel/floors?floor=2', null),
  'floor3': ('Suites · Floor 3', '/hotel/floors?floor=3', null),
  'restaurant': ('Restaurant', '/hotel/restaurant', FacilityId.restaurant),
  'laundry': ('Laundry', '/hotel/laundry', FacilityId.laundry),
  'workshop': ('Workshop', '/hotel/maintenance', FacilityId.workshop),
  'garden': ('Garden', '/hotel/facility/garden', FacilityId.garden),
  'pool': ('Pool', '/hotel/facility/pool', FacilityId.pool),
  'spa': ('Spa', '/hotel/facility/spa', FacilityId.spa),
  'playroom': ('Playroom', '/hotel/facility/playroom', FacilityId.playroom),
  'rooftop': ('Rooftop', '/hotel/facility/rooftop', FacilityId.rooftop),
};

Set<String> openMapAreas(HotelState h) => {
  for (final e in mapTargets.entries)
    if (e.key.startsWith('floor')
        ? h.rooms.any(
            (r) =>
                'floor${r.floorNumber}' == e.key &&
                r.roomState != RoomState.locked,
          )
        : (e.value.$3 == null || h.facilityUnlocked(e.value.$3!)))
      e.key,
};

class HotelMapScreen extends ConsumerWidget {
  const HotelMapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gs = ref.watch(gameProvider);
    final h = gs.hotel;
    final open = openMapAreas(h);
    final engine = ref.read(gameProvider.notifier).engine;
    final m = engine.activeMission;
    String? missionRoute;
    if (m != null) {
      final i = GameEngine.missions
          .currentObjective(engine.progress, m)
          .clamp(0, m.objectives.length - 1);
      missionRoute = routeForObjective(m.objectives[i], m).split('?').first;
    }
    return Scaffold(
      body: SceneStage(
        painter: HotelMapPainter(
          property: propertyById(gs.activePropertyId),
          unlocked: open,
        ),
        pieces: [
          for (final e in mapAreas.entries)
            StagePiece(
              e.value,
              Bouncy(
                key: Key('map_${e.key}'),
                semantics: mapTargets[e.key]!.$1,
                onTap: () {
                  if (open.contains(e.key)) {
                    context.go(mapTargets[e.key]!.$2);
                  } else {
                    showHint(ref, Hint.notUnlocked);
                  }
                },
                child: Stack(
                  children: [
                    if (missionRoute != null &&
                        mapTargets[e.key]!.$2.split('?').first == missionRoute)
                      const Positioned.fill(child: PulseGlow()),
                    Align(
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: FittedBox(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Palette.cream.withValues(alpha: .9),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (!open.contains(e.key))
                                  const GlyphIcon(Glyph.lock, size: 16),
                                Text(
                                  mapTargets[e.key]!.$1,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                    color: Palette.ink,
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
              ),
            ),
        ],
        overlay: [
          Positioned(
            left: 10,
            top: 10,
            child: Bouncy(
              key: const Key('map_home'),
              semantics: 'Home',
              onTap: () => context.go('/'),
              child: const GlyphIcon(Glyph.home, size: 46),
            ),
          ),
          Positioned(
            right: 10,
            top: 10,
            child: PaperCard(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: Text(
                propertyById(gs.activePropertyId).name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          if (m != null)
            Positioned(
              right: 10,
              bottom: 10,
              child: PaperCard(
                color: Palette.yellow,
                padding: const EdgeInsets.all(8),
                child: Text(
                  'Mission: ${m.title} · ${facilityLabel(m.location)}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
