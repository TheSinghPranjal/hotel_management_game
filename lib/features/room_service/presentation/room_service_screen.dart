import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/game_controller.dart';
import '../../../core/art/palette.dart';
import '../../../core/art/scenes_more.dart';
import '../../../core/audio/audio_manager.dart';
import '../../../core/engine/enums.dart';
import '../../../core/engine/items.dart';
import '../../../ui/widgets/art_widgets.dart';
import '../../../ui/widgets/collapsible_panel.dart';
import '../../../ui/widgets/scene_stage.dart';
import '../../hotel_world/domain/game_engine.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../../tasks/domain/hotel_service_task.dart';

/// Pick requested items from the shelves onto the trolley, then wheel the
/// trolley to the right room's request card.
class RoomServiceScreen extends ConsumerStatefulWidget {
  const RoomServiceScreen({super.key});
  @override
  ConsumerState<RoomServiceScreen> createState() => _RoomServiceScreenState();
}

class _RoomServiceScreenState extends ConsumerState<RoomServiceScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _roll = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void dispose() {
    _roll.dispose();
    super.dispose();
  }

  Future<void> _deliver(String roomId) async {
    if (_roll.isAnimating) return;
    ref.read(audioProvider).play(Sfx.trolley);
    await _roll.forward(from: 0);
    ref.act((e) => e.deliverRoomService(roomId));
    if (mounted) _roll.value = 0;
  }

  @override
  Widget build(BuildContext context) {
    final h = ref.watch(gameProvider).hotel;
    final requests = h.openTasks
        .where((t) => t.taskType == TaskType.roomService)
        .toList();
    final kitchenOpen = h.facilityUnlocked(FacilityId.restaurant);
    final shelves = <(String, List<ItemType>)>[
      (
        'Linen cupboard',
        [
          for (final i in roomServiceItems)
            if (itemSource(i) == ItemSource.linen) i,
        ],
      ),
      (
        'Pantry',
        [
          for (final i in roomServiceItems)
            if (itemSource(i) == ItemSource.pantry) i,
        ],
      ),
      if (kitchenOpen)
        (
          'From the kitchen',
          [
            for (final i in roomServiceItems)
              if (itemSource(i) == ItemSource.kitchen) i,
          ],
        ),
    ];
    final trolley = h.serviceTrolley.entries
        .expand((e) => List.filled(e.value, e.key))
        .toList();

    return SceneStage(
      painter: const PantryPainter(),
      pieces: [
        for (var s = 0; s < shelves.length; s++)
          for (var i = 0; i < shelves[s].$2.length; i++)
            StagePiece(
              _shelfSlot(s, i),
              _ShelfItem(
                item: shelves[s].$2[i],
                hotel: h,
                onLoad: () => ref.act((e) => e.loadItem(shelves[s].$2[i])),
              ),
            ),
        // The service trolley (drop items on it, tap items to put back).
        StagePiece(
          const Rect.fromLTWH(560, 640, 480, 250),
          AnimatedBuilder(
            animation: _roll,
            builder: (context, child) => Transform.translate(
              offset: Offset(-_roll.value * 600 * StageScale.of(context), 0),
              child: child,
            ),
            child: DropSpot(
              key: const Key('service_trolley_drop'),
              accepts: (d) => d.kind == 'item',
              onDrop: (d) => ref.act((e) => e.loadItem(d.item!)),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _roll,
                      builder: (_, _) => CustomPaint(
                        painter: TrolleyPainter(
                          service: true,
                          wheel: _roll.value * 2,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: 125 * StageScale.of(context),
                    child: FittedBox(
                      child: Row(
                        children: [
                          for (var i = 0; i < trolley.length; i++)
                            Bouncy(
                              key: Key('trolley_item_$i'),
                              semantics: 'Put back',
                              onTap: () =>
                                  ref.act((e) => e.unloadItem(trolley[i])),
                              child: ItemIcon(trolley[i], size: 90),
                            ),
                          if (trolley.isEmpty)
                            const SizedBox(width: 300, height: 90),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
      overlay: [
        Positioned(
          left: 8,
          top: 8,
          bottom: 8,
          width: 210,
          child: Align(
            alignment: Alignment.topLeft,
            child: CollapsiblePanel(
              title: 'Requests',
              icon: const ItemIcon(ItemType.breakfastTray),
              count: requests.length,
              child: ListView(
                shrinkWrap: true,
                children: [
                  PaperCard(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Room requests',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: Palette.ink,
                          ),
                        ),
                        if (requests.isEmpty)
                          const Text(
                            'No requests right now.',
                            style: TextStyle(fontSize: 13),
                          ),
                        if (trolley.isNotEmpty && requests.isNotEmpty)
                          const Text(
                            'Drag the trolley onto a card!',
                            style: TextStyle(
                              fontSize: 12,
                              color: Palette.inkSoft,
                            ),
                          ),
                      ],
                    ),
                  ),
                  for (final t in requests)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: _RequestCard(
                        task: t,
                        hotel: h,
                        onDeliver: () => _deliver(t.roomId!),
                        onCook: (dish) =>
                            context.go('/hotel/restaurant?cook=${dish.name}'),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (trolley.isNotEmpty)
          Positioned(
            right: 8,
            bottom: 8,
            child: DraggableThing(
              key: const Key('service_trolley_handle'),
              data: const DragItem.id('serviceHandle', 'cart'),
              child: PaperCard(
                color: Palette.yellow,
                padding: const EdgeInsets.all(6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const ItemIcon(ItemType.breakfastTray, size: 40),
                    CountBadge(trolley.length),
                    const Text(
                      ' Push the trolley',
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
      ],
    );
  }

  Rect _shelfSlot(int shelf, int i) {
    // Two big shelf units; the third group goes along the bottom shelf.
    final unitX = shelf == 1 ? 980.0 : 420.0;
    final row = shelf == 2 ? 2 : (i ~/ 4);
    final col = shelf == 2 ? i : i % 4;
    final x = shelf == 2 ? 420.0 + col * 108 : unitX + 10 + col * 128;
    final y = 120.0 + row * 170;
    return Rect.fromLTWH(x, y, shelf == 2 ? 104 : 120, 130);
  }
}

class _ShelfItem extends StatelessWidget {
  const _ShelfItem({
    required this.item,
    required this.hotel,
    required this.onLoad,
  });
  final ItemType item;
  final HotelState hotel;
  final VoidCallback onLoad;
  @override
  Widget build(BuildContext context) {
    final n = GameEngine.roomService.available(hotel, item);
    final unlimited = itemSource(item) == ItemSource.pantry;
    return DraggableThing(
      key: Key('shelf_${item.name}'),
      data: DragItem.item(item),
      onTap: onLoad,
      enabled: n > 0,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: FittedBox(child: ItemIcon(item, size: 100))),
          if (!unlimited)
            Positioned(
              right: 0,
              top: 0,
              child: CountBadge(
                n,
                color: n > 0 ? Palette.garden : Palette.wall,
              ),
            ),
        ],
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.task,
    required this.hotel,
    required this.onDeliver,
    required this.onCook,
  });
  final HotelServiceTask task;
  final HotelState hotel;
  final VoidCallback onDeliver;
  final void Function(ItemType dish) onCook;

  @override
  Widget build(BuildContext context) {
    final room = hotel.room(task.roomId);
    final guest = hotel.guest(task.guestId);
    return DragTarget<DragItem>(
      onWillAcceptWithDetails: (d) => d.data.kind == 'serviceHandle',
      onAcceptWithDetails: (_) => onDeliver(),
      builder: (context, cand, _) => Bouncy(
        key: Key('request_${task.roomId}'),
        semantics: 'Deliver to room ${room?.roomNumber}',
        onTap: hotel.serviceTrolley.isEmpty ? null : onDeliver,
        child: PaperCard(
          color: cand.isNotEmpty ? Palette.yellow : Palette.cream,
          padding: const EdgeInsets.all(6),
          child: Row(
            children: [
              if (guest != null)
                CharacterView(guest.characterId, height: 48, animate: false),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Room ${room?.roomNumber ?? '?'}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: Palette.ink,
                      ),
                    ),
                    Wrap(
                      spacing: 2,
                      runSpacing: 2,
                      children: [
                        for (final e in task.requiredItems.entries)
                          for (var i = 0; i < e.value; i++)
                            GestureDetector(
                              onTap:
                                  itemSource(e.key) == ItemSource.kitchen &&
                                      (hotel.restaurant.prepared[e.key] ?? 0) ==
                                          0 &&
                                      hotel.facilityUnlocked(
                                        FacilityId.restaurant,
                                      )
                                  ? () => onCook(e.key)
                                  : null,
                              child: Stack(
                                children: [
                                  ItemIcon(
                                    e.key,
                                    size: 34,
                                    dim: i < (task.deliveredItems[e.key] ?? 0),
                                  ),
                                  if ((hotel.serviceTrolley[e.key] ?? 0) > i)
                                    const Positioned(
                                      right: 0,
                                      bottom: 0,
                                      child: GlyphIcon(Glyph.check, size: 14),
                                    ),
                                ],
                              ),
                            ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
