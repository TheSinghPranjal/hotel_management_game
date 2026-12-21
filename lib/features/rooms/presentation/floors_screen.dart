import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/game_controller.dart';
import '../../../core/art/character_painter.dart';
import '../../../core/art/palette.dart';
import '../../../core/art/scenes_more.dart';
import '../../../core/audio/audio_manager.dart';
import '../../../core/engine/enums.dart';
import '../../../ui/widgets/art_widgets.dart';
import '../../../ui/widgets/scene_stage.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../../progression/data/properties.dart';
import '../../reception/presentation/room_board.dart';
import '../domain/entities/hotel_room.dart';

/// A hotel corridor; ride the elevator between floors, tap a door to enter.
class FloorsScreen extends ConsumerStatefulWidget {
  const FloorsScreen({super.key, this.floor});
  final int? floor;
  @override
  ConsumerState<FloorsScreen> createState() => _FloorsScreenState();
}

class _FloorsScreenState extends ConsumerState<FloorsScreen> {
  late int _floor = widget.floor ?? 1;
  String? _opening;
  bool _goingUp = true;

  static const doorXs = [230.0, 510.0, 790.0, 1070.0];

  bool _floorOpen(HotelState h, int f) =>
      h.rooms.any((r) => r.floorNumber == f && r.roomState != RoomState.locked);

  void _ride(HotelState h, int f) {
    if (f == _floor) return;
    if (!_floorOpen(h, f)) {
      showHint(ref, Hint.notUnlocked);
      return;
    }
    ref.read(audioProvider).play(Sfx.elevator);
    setState(() {
      _goingUp = f > _floor;
      _floor = f;
    });
  }

  Future<void> _enter(HotelRoom r) async {
    if (r.roomState == RoomState.locked) {
      showHint(ref, Hint.notUnlocked);
      return;
    }
    ref.read(audioProvider).play(Sfx.door);
    setState(() => _opening = r.roomId);
    await Future<void>.delayed(const Duration(milliseconds: 420));
    if (mounted) context.go('/hotel/room/${r.roomId}');
  }

  @override
  Widget build(BuildContext context) {
    final gs = ref.watch(gameProvider);
    final h = gs.hotel;
    final prop = propertyById(gs.activePropertyId);
    final floors = (h.rooms.map((r) => r.floorNumber).toSet().toList()..sort());
    final rooms = h.rooms.where((r) => r.floorNumber == _floor).toList()
      ..sort((a, b) => a.roomNumber.compareTo(b.roomNumber));

    final pieces = <StagePiece>[
      for (var i = 0; i < rooms.length && i < doorXs.length; i++) ...[
        StagePiece(
          Rect.fromLTWH(doorXs[i] - 85, 300, 170, 340),
          Bouncy(
            key: Key('door_${rooms[i].roomId}'),
            semantics: 'Room ${rooms[i].roomNumber}',
            onTap: () => _enter(rooms[i]),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: _opening == rooms[i].roomId ? 1 : 0),
              duration: const Duration(milliseconds: 380),
              builder: (_, t, _) => CustomPaint(
                painter: DoorPainter(
                  number: rooms[i].roomNumber,
                  color: rooms[i].roomState == RoomState.locked
                      ? Palette.wall
                      : Color(prop.accent),
                  open: t,
                  badge: roomStateColor(rooms[i].roomState),
                ),
              ),
            ),
          ),
        ),
        StagePiece(
          Rect.fromLTWH(doorXs[i] - 120, 180, 240, 110),
          _DoorSign(room: rooms[i], hotel: h),
        ),
      ],
      // Guests walking to their rooms on this floor.
      for (final g in h.guests.where(
        (g) =>
            g.guestStatus == GuestStatus.goingToRoom &&
            h.room(g.assignedRoomId)?.floorNumber == _floor,
      ))
        StagePiece.standing(
          Offset(
            doorXs[rooms
                    .indexWhere((r) => r.roomId == g.assignedRoomId)
                    .clamp(0, 3)] +
                120,
            800,
          ),
          const Size(160, 210),
          CharacterView(g.characterId, pose: Pose.walk, height: 210),
        ),
      // Housekeeping cart & trolleys parked in the corridor.
      StagePiece(
        const Rect.fromLTWH(60, 660, 200, 200),
        Bouncy(
          semantics: 'Luggage trolley',
          onTap: () => context.go('/hotel/luggage'),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const ItemIcon(ItemType.suitcase, size: 130),
              Positioned(
                top: 10,
                right: 20,
                child: CountBadge(h.luggageTrolley.length),
              ),
            ],
          ),
        ),
      ),
      StagePiece(
        const Rect.fromLTWH(1180, 680, 200, 180),
        Bouncy(
          semantics: 'Room service trolley',
          onTap: () => context.go('/hotel/room-service'),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const ItemIcon(ItemType.breakfastTray, size: 140),
              Positioned(
                top: 10,
                right: 20,
                child: CountBadge(
                  h.serviceTrolley.values.fold(0, (a, b) => a + b),
                ),
              ),
            ],
          ),
        ),
      ),
      // Elevator buttons.
      for (var i = 0; i < floors.length; i++)
        StagePiece(
          Rect.fromLTWH(1410, 270.0 + (floors.length - 1 - i) * 120, 130, 100),
          Bouncy(
            key: Key('floor_btn_${floors[i]}'),
            semantics: 'Floor ${floors[i]}',
            onTap: () => _ride(h, floors[i]),
            child: Container(
              decoration: BoxDecoration(
                color: floors[i] == _floor ? Palette.yellow : Palette.cream,
                shape: BoxShape.circle,
                border: Border.all(color: Palette.woodDark, width: 3),
              ),
              alignment: Alignment.center,
              child: _floorOpen(h, floors[i])
                  ? FittedBox(
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Text(
                          '${floors[i]}',
                          style: const TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.w900,
                            color: Palette.ink,
                          ),
                        ),
                      ),
                    )
                  : const FractionallySizedBox(
                      widthFactor: .5,
                      child: FittedBox(child: GlyphIcon(Glyph.lock)),
                    ),
            ),
          ),
        ),
    ];

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 520),
      transitionBuilder: (child, a) {
        final inbound = child.key == ValueKey(_floor);
        final dir = (_goingUp ? -1.0 : 1.0) * (inbound ? 1 : -1);
        return SlideTransition(
          position: Tween(
            begin: Offset(0, dir),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: a, curve: Curves.easeInOut)),
          child: child,
        );
      },
      child: SceneStage(
        key: ValueKey(_floor),
        painter: CorridorPainter(floor: _floor, wall: Color(prop.wall)),
        pieces: pieces,
      ),
    );
  }
}

/// Little sign above a door: what the room needs right now.
class _DoorSign extends StatelessWidget {
  const _DoorSign({required this.room, required this.hotel});
  final HotelRoom room;
  final HotelState hotel;
  @override
  Widget build(BuildContext context) {
    final guest = hotel.guest(room.assignedGuestId);
    final requests = hotel.openTasks
        .where(
          (t) => t.roomId == room.roomId && t.taskType == TaskType.roomService,
        )
        .expand((t) => t.requiredItems.keys)
        .toList();
    final bags = hotel.luggage
        .where(
          (l) =>
              l.destinationRoomId == room.roomId &&
              l.deliveryState != DeliveryState.delivered,
        )
        .length;
    final icons = <Widget>[
      if (room.roomState == RoomState.needsCleaning ||
          room.roomState == RoomState.cleaning)
        const ItemIcon(ItemType.broom, size: 60),
      if (room.roomState == RoomState.inspection)
        const GlyphIcon(Glyph.magnifier, size: 56),
      if (room.roomState == RoomState.maintenance ||
          room.maintenanceIssueId != null)
        const ItemIcon(ItemType.spanner, size: 56),
      if (guest != null)
        CharacterView(guest.characterId, height: 80, animate: false),
      if (bags > 0) const ItemIcon(ItemType.suitcase, size: 54),
      for (final r in requests.take(2)) ItemIcon(r, size: 54),
      if (room.roomState == RoomState.ready)
        const GlyphIcon(Glyph.sparkle, size: 50),
    ];
    if (icons.isEmpty) return const SizedBox.shrink();
    return FittedBox(
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Palette.cream.withValues(alpha: .9),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Palette.wood, width: 2),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: icons),
      ),
    );
  }
}
