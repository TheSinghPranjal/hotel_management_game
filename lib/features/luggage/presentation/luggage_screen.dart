import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/game_controller.dart';
import '../../../core/art/character_painter.dart';
import '../../../core/art/palette.dart';
import '../../../core/art/scenes.dart';
import '../../../core/art/scenes_more.dart';
import '../../../core/audio/audio_manager.dart';
import '../../../core/engine/enums.dart';
import '../../../ui/widgets/art_widgets.dart';
import '../../../ui/widgets/scene_stage.dart';
import '../../guests/data/characters.dart';
import '../../hotel_world/domain/game_engine.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../domain/luggage.dart';

/// Bellhop: load the guests' bags on the trolley, roll it to their doors.
class LuggageScreen extends ConsumerStatefulWidget {
  const LuggageScreen({super.key});
  @override
  ConsumerState<LuggageScreen> createState() => _LuggageScreenState();
}

class _LuggageScreenState extends ConsumerState<LuggageScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _roll = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  double _targetX = 0;

  @override
  void dispose() {
    _roll.dispose();
    super.dispose();
  }

  Future<void> _deliver(String roomId, double doorX) async {
    if (_roll.isAnimating) return;
    ref.read(audioProvider).play(Sfx.trolley);
    setState(() => _targetX = doorX);
    await _roll.forward(from: 0);
    ref.act((e) => e.deliverLuggage(roomId));
    if (mounted) await _roll.reverse();
  }

  Color _bagColor(Luggage l, HotelState h) {
    final g = h.guest(l.guestId);
    return Color(characters[g?.characterId]?.accent ?? 0xFFE69B85);
  }

  @override
  Widget build(BuildContext context) {
    final h = ref.watch(gameProvider).hotel;
    final waiting = GameEngine.luggage.waitingBags(h);
    final onTrolley = [for (final id in h.luggageTrolley) ?h.bag(id)];
    final rooms = {
      for (final l in onTrolley)
        if (l.destinationRoomId != null) l.destinationRoomId!,
    }.toList();

    return SceneStage(
      painter: LobbyPainter(level: h.upgradeLevel(UpgradeTarget.reception)),
      pieces: [
        // Bags waiting by the entrance.
        for (var i = 0; i < waiting.length && i < 8; i++)
          StagePiece.standing(
            Offset(110.0 + (i % 4) * 95, 560.0 + (i ~/ 4) * 170),
            const Size(110, 150),
            DraggableThing(
              key: Key('bag_${waiting[i].luggageId}'),
              data: DragItem.id('bag', waiting[i].luggageId),
              onTap: () => ref.act((e) => e.loadLuggage(waiting[i].luggageId)),
              child: _BagTag(
                bag: waiting[i],
                hotel: h,
                color: _bagColor(waiting[i], h),
              ),
            ),
          ),
        if (waiting.isEmpty && onTrolley.isEmpty)
          StagePiece(
            const Rect.fromLTWH(100, 420, 420, 200),
            const Center(
              child: _Note('No bags waiting.\nCheck in a guest first!'),
            ),
          ),
        // The trolley, rolling towards a door when delivering.
        StagePiece(
          const Rect.fromLTWH(0, 0, 1600, 900),
          AnimatedBuilder(
            animation: _roll,
            builder: (context, _) {
              final s = StageScale.of(context);
              final t = Curves.easeInOut.transform(_roll.value);
              final x = 560 + (_targetX - 640) * t;
              return Stack(
                children: [
                  Positioned(
                    left: (x - 170) * s,
                    top: 690 * s,
                    child: CharacterView(
                      'benny_beaver',
                      pose: _roll.isAnimating ? Pose.walk : Pose.carrying,
                      height: 220 * s,
                    ),
                  ),
                  if (onTrolley.isNotEmpty && !_roll.isAnimating)
                    Positioned(
                      left: (x + 300) * s,
                      top: 400 * s,
                      child: DraggableThing(
                        key: const Key('trolley_handle'),
                        data: const DragItem.id('trolleyHandle', 'luggage'),
                        child: const PaperCard(
                          color: Palette.yellow,
                          padding: EdgeInsets.all(6),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ItemIcon(ItemType.suitcase, size: 36),
                              Text(
                                ' Push!',
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: Palette.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    left: x * s,
                    top: 470 * s,
                    width: 380 * s,
                    height: 440 * s,
                    child: DropSpot(
                      key: const Key('luggage_trolley_drop'),
                      accepts: (d) => d.kind == 'bag',
                      onDrop: (d) => ref.act((e) => e.loadLuggage(d.id!)),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            top: 130 * s,
                            child: CustomPaint(
                              painter: TrolleyPainter(wheel: _roll.value * 3),
                            ),
                          ),
                          for (var i = 0; i < onTrolley.length && i < 6; i++)
                            Positioned(
                              left: (40 + (i % 3) * 100) * s,
                              top: (220 - (i ~/ 3) * 130) * s,
                              width: 110 * s,
                              height: 150 * s,
                              child: Bouncy(
                                key: Key(
                                  'trolley_bag_${onTrolley[i].luggageId}',
                                ),
                                semantics: 'Take the bag off',
                                onTap: () => ref.act(
                                  (e) =>
                                      e.unloadLuggage(onTrolley[i].luggageId),
                                ),
                                child: _BagTag(
                                  bag: onTrolley[i],
                                  hotel: h,
                                  color: _bagColor(onTrolley[i], h),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        // Doors for the rooms on the trolley.
        for (var i = 0; i < rooms.length && i < 4; i++)
          StagePiece(
            Rect.fromLTWH(
              1040.0 + (i % 2) * 260,
              120.0 + (i ~/ 2) * 360,
              220,
              330,
            ),
            _DoorDrop(
              key: Key('luggage_door_${rooms[i]}'),
              number: h.room(rooms[i])?.roomNumber ?? 0,
              onDeliver: () => _deliver(rooms[i], 1040.0 + (i % 2) * 260),
            ),
          ),
      ],
      overlay: const [
        Positioned(
          left: 8,
          top: 8,
          child: _Note(
            'Drag bags onto the trolley,\nthen drag the trolley to the door.',
          ),
        ),
      ],
    );
  }
}

class _BagTag extends StatelessWidget {
  const _BagTag({required this.bag, required this.hotel, required this.color});
  final Luggage bag;
  final HotelState hotel;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final room = hotel.room(bag.destinationRoomId);
    return LayoutBuilder(
      builder: (context, c) {
        return Stack(
          alignment: Alignment.topCenter,
          children: [
            Positioned.fill(
              top: c.maxHeight * .22,
              child: FittedBox(
                child: ItemIcon(
                  switch (bag.kind) {
                    LuggageKind.bag => ItemType.basket,
                    LuggageKind.stroller => ItemType.babyCot,
                    _ => ItemType.suitcase,
                  },
                  size: 100,
                  tint: color,
                ),
              ),
            ),
            if (room != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: Palette.cream,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Palette.wood),
                ),
                child: FittedBox(
                  child: Text(
                    '${room.roomNumber}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: Palette.ink,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DoorDrop extends StatelessWidget {
  const _DoorDrop({super.key, required this.number, required this.onDeliver});
  final int number;
  final VoidCallback onDeliver;
  @override
  Widget build(BuildContext context) => DragTarget<DragItem>(
    onWillAcceptWithDetails: (d) => d.data.kind == 'trolleyHandle',
    onAcceptWithDetails: (_) => onDeliver(),
    builder: (context, cand, _) => Bouncy(
      semantics: 'Deliver to room $number',
      onTap: onDeliver,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: cand.isNotEmpty
              ? const [
                  BoxShadow(
                    color: Palette.yellow,
                    blurRadius: 20,
                    spreadRadius: 6,
                  ),
                ]
              : null,
        ),
        child: CustomPaint(
          painter: DoorPainter(
            number: number,
            color: Palette.accent,
            badge: Palette.yellow,
          ),
        ),
      ),
    ),
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => PaperCard(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: Palette.ink,
      ),
    ),
  );
}
