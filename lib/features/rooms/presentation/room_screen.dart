import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
import '../../decoration/data/decor_catalog.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../../housekeeping/domain/housekeeping_service.dart';
import '../../housekeeping/presentation/mess_widgets.dart';
import '../../reception/presentation/room_board.dart';
import '../domain/entities/hotel_room.dart';

/// Inside a guest room: tidy it, inspect it, deliver to the guests in it.
class RoomScreen extends ConsumerStatefulWidget {
  const RoomScreen({super.key, required this.roomId});
  final String roomId;
  @override
  ConsumerState<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends ConsumerState<RoomScreen> {
  bool _lights = true;
  bool _curtains = true;
  bool _sparkle = false;
  // Which mess slots the child has already cleared this visit (keeps the
  // remaining pieces where they were).
  final Set<int> _goneRubbish = {},
      _goneTowels = {},
      _goneDust = {},
      _goneBath = {};

  static const rubbishSlots = [
    Offset(520, 770),
    Offset(880, 800),
    Offset(360, 720),
    Offset(1040, 840),
    Offset(700, 850),
    Offset(420, 860),
  ];
  static const towelSlots = [
    Offset(980, 700),
    Offset(330, 820),
    Offset(620, 700),
  ];
  static const dustSlots = [
    Rect.fromLTWH(720, 150, 170, 110),
    Rect.fromLTWH(290, 530, 110, 90),
    Rect.fromLTWH(830, 250, 170, 110),
    Rect.fromLTWH(820, 380, 200, 90),
  ];
  static const bathSlots = [
    Rect.fromLTWH(1235, 175, 130, 150),
    Rect.fromLTWH(1380, 540, 160, 90),
    Rect.fromLTWH(1225, 370, 150, 60),
  ];
  static const rubbishKinds = [
    ItemType.rubbish,
    ItemType.dirtyPlate,
    ItemType.cup,
    ItemType.glass,
  ];

  @override
  void didUpdateWidget(RoomScreen old) {
    super.didUpdateWidget(old);
    if (old.roomId != widget.roomId) {
      _goneRubbish.clear();
      _goneTowels.clear();
      _goneDust.clear();
      _goneBath.clear();
    }
  }

  bool _clean(CleaningAction a) => ref.act((e) => e.clean(widget.roomId, a));

  /// Visible slots for a mess type given how many the engine says are left.
  List<int> _slots(int left, Set<int> gone, int max) {
    final total = (left + gone.length).clamp(0, max);
    return [
      for (var i = 0; i < total; i++)
        if (!gone.contains(i)) i,
    ].take(left).toList();
  }

  @override
  Widget build(BuildContext context) {
    final h = ref.watch(gameProvider).hotel;
    final room = h.room(widget.roomId);
    if (room == null) {
      return Center(
        child: StoryButton(
          label: 'Back to the corridor',
          onTap: () => context.go('/hotel/floors'),
        ),
      );
    }
    final c = room.cleaning;
    final messy =
        c != null &&
        (room.roomState == RoomState.needsCleaning ||
            room.roomState == RoomState.cleaning);
    final guest = h.guest(room.assignedGuestId);
    final inRoom =
        guest != null &&
        (guest.guestStatus == GuestStatus.inRoom ||
            guest.guestStatus == GuestStatus.goingToRoom);
    final bagsHere = h.luggage
        .where(
          (l) =>
              l.destinationRoomId == room.roomId &&
              l.deliveryState == DeliveryState.delivered,
        )
        .toList();
    final bagsOnTrolley = h.luggageTrolley
        .where((id) => h.bag(id)?.destinationRoomId == room.roomId)
        .length;
    final request = h.openTasks
        .where(
          (t) => t.roomId == room.roomId && t.taskType == TaskType.roomService,
        )
        .firstOrNull;
    final trolleyCount = h.serviceTrolley.values.fold(0, (a, b) => a + b);
    final decor = h.decor[room.roomId] ?? const [];

    final pieces = <StagePiece>[
      // Placed decorations.
      for (final d in decor)
        if (decorById(d.itemId) case final def?)
          StagePiece.standing(
            Offset(d.x * kSceneW, d.y * kSceneH),
            const Size(180, 180),
            IgnorePointer(
              child: DecorIcon(
                def.kind,
                Color(def.variants[d.variant % def.variants.length]),
                size: 180,
              ),
            ),
          ),
      // Light switch and curtains (just for fun).
      StagePiece(
        const Rect.fromLTWH(1110, 330, 60, 90),
        Bouncy(
          key: const Key('light_switch'),
          semantics: 'Light switch',
          onTap: () {
            ref.read(audioProvider).play(Sfx.pop);
            setState(() => _lights = !_lights);
          },
          child: Container(
            decoration: BoxDecoration(
              color: Palette.cream,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Palette.wood, width: 2),
            ),
            child: Center(
              child: FractionallySizedBox(
                widthFactor: .4,
                heightFactor: .5,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _lights ? Palette.yellow : Palette.inkSoft,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      StagePiece(
        Rect.fromLTWH(
          h.upgradeLevel(UpgradeTarget.guestRooms) >= 2 ? 330 : 380,
          110,
          h.upgradeLevel(UpgradeTarget.guestRooms) >= 2 ? 360 : 260,
          230,
        ),
        Bouncy(
          semantics: 'Curtains',
          onTap: () {
            ref.read(audioProvider).play(Sfx.swish);
            setState(() => _curtains = !_curtains);
          },
          child: const SizedBox.expand(),
        ),
      ),
      if (messy) ..._messPieces(room, c),
      // Delivered luggage beside the bed.
      for (var i = 0; i < bagsHere.length && i < 4; i++)
        StagePiece.standing(
          Offset(1060.0 + i * 50, 690.0 + (i % 2) * 20),
          const Size(110, 110),
          const ItemIcon(ItemType.suitcase, size: 110),
        ),
      if (inRoom) ...[
        StagePiece.standing(
          const Offset(760, 820),
          const Size(200, 260),
          DropSpot(
            key: const Key('room_guest'),
            accepts: (d) =>
                d.kind == 'serviceTrolley' || d.kind == 'luggageTrolley',
            onDrop: (d) {
              if (d.kind == 'serviceTrolley') {
                if (ref.act((e) => e.deliverRoomService(room.roomId))) {
                  setState(() => _sparkle = true);
                }
              } else {
                ref.act((e) => e.deliverLuggage(room.roomId));
              }
            },
            child: CharacterView(
              guest.characterId,
              pose: request != null
                  ? Pose.waiting
                  : (_lights ? Pose.happy : Pose.sleeping),
              height: 260,
            ),
          ),
        ),
        for (var i = 0; i < guest.companions.length && i < 3; i++)
          StagePiece.standing(
            Offset(600.0 - i * 120, 830),
            const Size(150, 195),
            CharacterView(
              guest.companions[i],
              pose: _lights ? Pose.happy : Pose.sleeping,
              height: 195,
            ),
          ),
        if (request != null)
          StagePiece.standing(
            const Offset(820, 560),
            const Size(300, 110),
            _RequestBubble(items: request.requiredItems),
          ),
      ],
      if (_sparkle)
        StagePiece(
          const Rect.fromLTWH(300, 100, 1000, 700),
          SparkleBurst(onDone: () => setState(() => _sparkle = false)),
        ),
    ];

    // Trolleys to drag onto the guest.
    final trolleys = <Widget>[
      if (inRoom && trolleyCount > 0)
        DraggableThing(
          key: const Key('service_trolley'),
          data: const DragItem.id('serviceTrolley', 'trolley'),
          child: _TrolleyChip(
            icon: ItemType.breakfastTray,
            count: trolleyCount,
            label: 'Drag to guest',
          ),
        ),
      if (inRoom && bagsOnTrolley > 0)
        DraggableThing(
          key: const Key('luggage_trolley'),
          data: const DragItem.id('luggageTrolley', 'trolley'),
          child: _TrolleyChip(
            icon: ItemType.suitcase,
            count: bagsOnTrolley,
            label: 'Drag to guest',
          ),
        ),
    ];

    return SceneStage(
      painter: RoomInteriorPainter(
        type: room.roomType,
        made: c == null || !messy || c.blanketPulled,
        pillows: c == null || !messy ? 2 : c.pillowsPlaced,
        towelsHung: c == null || !messy || c.towelsHung,
        soap: c == null || !messy || c.soapRefilled,
        paper: c == null || !messy || c.toiletPaperPlaced,
        bathroomClean: c == null || !messy || c.bathroomLeft == 0,
        roomLevel: h.upgradeLevel(UpgradeTarget.guestRooms),
        bedLevel: h.upgradeLevel(UpgradeTarget.beds),
        furnitureLevel: h.upgradeLevel(UpgradeTarget.furniture),
        lightsOn: _lights,
        curtainsOpen: _curtains,
      ),
      pieces: pieces,
      overlay: [
        Positioned(
          left: 8,
          top: 8,
          child: _RoomHeader(
            room: room,
            onBack: () => context.go('/hotel/floors?floor=${room.floorNumber}'),
          ),
        ),
        // Supplies sit in a strip over the wardrobe so the floor stays reachable.
        if (messy)
          Positioned(left: 8, top: 70, bottom: 8, child: _SupplyTray(hotel: h)),
        if (messy || room.roomState == RoomState.inspection)
          Positioned(
            right: 8,
            bottom: 8,
            child: _Checklist(
              room: room,
              onInspect: () {
                if (ref.act((e) => e.inspect(room.roomId))) {
                  setState(() => _sparkle = true);
                }
              },
            ),
          ),
        if (trolleys.isNotEmpty)
          Positioned(
            left: 8,
            bottom: 8,
            child: Row(
              children: [
                for (final t in trolleys)
                  Padding(padding: const EdgeInsets.only(right: 8), child: t),
              ],
            ),
          ),
        if (room.roomState == RoomState.ready ||
            room.roomState == RoomState.available)
          Positioned(
            right: 8,
            bottom: 8,
            child: StoryButton(
              label: 'Decorate',
              compact: true,
              icon: const GlyphIcon(Glyph.paint, size: 24),
              color: Palette.lavender,
              onTap: () => context.go('/makeover?area=${room.roomId}'),
            ),
          ),
        if (room.maintenanceIssueId != null)
          Positioned(
            right: 8,
            bottom: 60,
            child: StoryButton(
              label: 'Fix it!',
              compact: true,
              icon: const ItemIcon(ItemType.spanner, size: 24),
              color: Palette.sky,
              onTap: () => context.go(
                '/hotel/maintenance?issue=${room.maintenanceIssueId}',
              ),
            ),
          ),
      ],
    );
  }

  List<StagePiece> _messPieces(HotelRoom room, CleaningChecklist c) => [
    // Rubbish bin and laundry basket (drop targets).
    StagePiece(
      const Rect.fromLTWH(1110, 640, 120, 140),
      DropSpot(
        key: const Key('bin'),
        showIdle: true,
        accepts: (d) => d.kind == 'rubbish',
        onDrop: (d) {
          if (_clean(CleaningAction.collectRubbish)) {
            setState(() => _goneRubbish.add(int.parse(d.id!)));
          }
        },
        child: const Padding(padding: EdgeInsets.all(8), child: _Bin()),
      ),
    ),
    StagePiece(
      const Rect.fromLTWH(1110, 470, 120, 130),
      DropSpot(
        key: const Key('linen_basket'),
        showIdle: true,
        accepts: (d) => d.kind == 'usedTowel',
        onDrop: (d) {
          if (_clean(CleaningAction.collectUsedTowel)) {
            setState(() => _goneTowels.add(int.parse(d.id!)));
          }
        },
        child: const ItemIcon(ItemType.basket, size: 150),
      ),
    ),
    for (final i in _slots(c.rubbishLeft, _goneRubbish, rubbishSlots.length))
      StagePiece.centered(
        rubbishSlots[i],
        const Size(100, 100),
        DraggableThing(
          key: Key('rubbish_$i'),
          data: DragItem.id('rubbish', '$i'),
          onTap: () {
            if (_clean(CleaningAction.collectRubbish)) {
              setState(() => _goneRubbish.add(i));
            }
          },
          child: ItemIcon(
            rubbishKinds[(i < c.rubbishKinds.length ? c.rubbishKinds[i] : i) %
                rubbishKinds.length],
            size: 100,
          ),
        ),
      ),
    for (final i in _slots(c.usedTowelsLeft, _goneTowels, towelSlots.length))
      StagePiece.centered(
        towelSlots[i],
        const Size(120, 100),
        DraggableThing(
          key: Key('used_towel_$i'),
          data: DragItem.id('usedTowel', '$i'),
          onTap: () {
            if (_clean(CleaningAction.collectUsedTowel)) {
              setState(() => _goneTowels.add(i));
            }
          },
          child: const ItemIcon(ItemType.dirtyTowel, size: 110),
        ),
      ),
    for (final i in _slots(c.dustLeft, _goneDust, dustSlots.length))
      StagePiece(
        dustSlots[i],
        RubSpot(
          key: Key('dust_$i'),
          onCleaned: () {
            if (_clean(CleaningAction.dust)) setState(() => _goneDust.add(i));
          },
        ),
      ),
    for (final i in _slots(c.bathroomLeft, _goneBath, bathSlots.length))
      StagePiece(
        bathSlots[i],
        RubSpot(
          key: Key('bath_$i'),
          color: const Color(0xFFB9C9A8),
          onCleaned: () {
            if (_clean(CleaningAction.scrubBathroom)) {
              setState(() => _goneBath.add(i));
            }
          },
        ),
      ),
    // The bed: swipe the blanket straight, drop pillows and gifts.
    StagePiece(
      const Rect.fromLTWH(380, 420, 520, 230),
      DropSpot(
        key: const Key('bed'),
        accepts: (d) =>
            d.item == ItemType.pillow || d.item == ItemType.giftBasket,
        onDrop: (d) => _clean(
          d.item == ItemType.pillow
              ? CleaningAction.placePillow
              : CleaningAction.placeWelcomeGift,
        ),
        child: c.blanketPulled
            ? const SizedBox.expand()
            : SwipeSpot(
                key: const Key('blanket'),
                label: 'Pull the blanket',
                onSwipe: () => _clean(CleaningAction.pullBlanket),
                child: const PulseGlow(
                  child: Center(
                    child: Text(
                      'Swipe!',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Palette.ink,
                      ),
                    ),
                  ),
                ),
              ),
      ),
    ),
    // Bathroom targets for supplies.
    StagePiece(
      const Rect.fromLTWH(1410, 230, 160, 160),
      DropSpot(
        key: const Key('towel_rail'),
        showIdle: !c.towelsHung,
        accepts: (d) => d.item == ItemType.towel,
        onDrop: (_) => _clean(CleaningAction.hangTowels),
        child: const SizedBox.expand(),
      ),
    ),
    StagePiece(
      const Rect.fromLTWH(1225, 330, 170, 90),
      DropSpot(
        key: const Key('sink'),
        showIdle: !c.soapRefilled,
        accepts: (d) => d.item == ItemType.soap,
        onDrop: (_) => _clean(CleaningAction.refillSoap),
        child: const SizedBox.expand(),
      ),
    ),
    StagePiece(
      const Rect.fromLTWH(1470, 420, 110, 110),
      DropSpot(
        key: const Key('paper_holder'),
        showIdle: !c.toiletPaperPlaced,
        accepts: (d) => d.item == ItemType.toiletPaper,
        onDrop: (_) => _clean(CleaningAction.placeToiletPaper),
        child: const SizedBox.expand(),
      ),
    ),
  ];
}

class _Bin extends StatelessWidget {
  const _Bin();
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Palette.garden,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(8),
        bottom: Radius.circular(20),
      ),
      border: Border.all(color: Palette.pencil(Palette.garden), width: 2),
    ),
  );
}

class _RoomHeader extends StatelessWidget {
  const _RoomHeader({required this.room, required this.onBack});
  final HotelRoom room;
  final VoidCallback onBack;
  @override
  Widget build(BuildContext context) => PaperCard(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Bouncy(
          key: const Key('room_back'),
          semantics: 'Back to the corridor',
          onTap: onBack,
          child: const GlyphIcon(Glyph.back, size: 30),
        ),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Room ${room.roomNumber} · ${roomTypeLabel(room.roomType)}',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: Palette.ink,
              ),
            ),
            Text(
              roomStateLabel(room.roomState),
              style: const TextStyle(fontSize: 13, color: Palette.ink),
            ),
          ],
        ),
      ],
    ),
  );
}

class _Checklist extends StatelessWidget {
  const _Checklist({required this.room, required this.onInspect});
  final HotelRoom room;
  final VoidCallback onInspect;
  @override
  Widget build(BuildContext context) {
    final c = room.cleaning;
    if (c == null) return const SizedBox.shrink();
    final rows = <(ItemType, String, bool)>[
      (
        ItemType.rubbish,
        'Rubbish & towels',
        c.rubbishLeft == 0 && c.usedTowelsLeft == 0,
      ),
      (ItemType.pillow, 'Make the bed', c.bedMade),
      (ItemType.cloth, 'Dust', c.dustLeft == 0),
      (ItemType.sponge, 'Bathroom', c.bathroomLeft == 0),
      (ItemType.towel, 'Fresh towels', c.towelsHung),
      (ItemType.soap, 'Soap & paper', c.toiletriesDone),
    ];
    final short = MediaQuery.sizeOf(context).height < 500;
    return PaperCard(
      key: const Key('checklist'),
      color: Palette.cream.withValues(alpha: .95),
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final r in rows)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ItemIcon(r.$1, size: 24),
                const SizedBox(width: 4),
                if (!short) ...[
                  Text(
                    r.$2,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Palette.ink,
                      decoration: r.$3 ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                Opacity(
                  opacity: r.$3 ? 1 : .15,
                  child: const GlyphIcon(Glyph.check, size: 18),
                ),
              ],
            ),
          if (room.roomState == RoomState.inspection) ...[
            const SizedBox(height: 6),
            StoryButton(
              key: const Key('btn_inspect'),
              label: 'Check it!',
              compact: true,
              color: Palette.yellow,
              icon: const GlyphIcon(Glyph.magnifier, size: 24),
              onTap: onInspect,
            ),
          ],
        ],
      ),
    );
  }
}

/// Fresh supplies from the housekeeping cart.
class _SupplyTray extends StatelessWidget {
  const _SupplyTray({required this.hotel});
  final HotelState hotel;
  @override
  Widget build(BuildContext context) {
    const items = [
      ItemType.pillow,
      ItemType.towel,
      ItemType.soap,
      ItemType.toiletPaper,
      ItemType.giftBasket,
    ];
    final short = MediaQuery.sizeOf(context).height < 500;
    return Align(
      alignment: Alignment.topLeft,
      child: PaperCard(
        color: Palette.softGreen.withValues(alpha: .95),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final i in items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DraggableThing(
                        key: Key('supply_${i.name}'),
                        data: DragItem.item(i),
                        enabled:
                            i == ItemType.pillow ||
                            i == ItemType.giftBasket ||
                            hotel.stock(i) > 0,
                        child: ItemIcon(i, size: short ? 44 : 54),
                      ),
                      if (i != ItemType.pillow && i != ItemType.giftBasket)
                        CountBadge(hotel.stock(i))
                      else if (!short)
                        Text(
                          itemLabel(i),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Palette.ink,
                          ),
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

class _RequestBubble extends StatelessWidget {
  const _RequestBubble({required this.items});
  final Map<ItemType, int> items;
  @override
  Widget build(BuildContext context) => FittedBox(
    child: Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Palette.cream,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Palette.wood, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final e in items.entries) ...[
            ItemIcon(e.key, size: 70),
            if (e.value > 1)
              Text(
                '×${e.value}',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                ),
              ),
          ],
        ],
      ),
    ),
  );
}

class _TrolleyChip extends StatelessWidget {
  const _TrolleyChip({
    required this.icon,
    required this.count,
    required this.label,
  });
  final ItemType icon;
  final int count;
  final String label;
  @override
  Widget build(BuildContext context) => PaperCard(
    color: Palette.yellow,
    padding: const EdgeInsets.all(6),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ItemIcon(icon, size: 46),
        CountBadge(count),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: Palette.ink,
          ),
        ),
      ],
    ),
  );
}
