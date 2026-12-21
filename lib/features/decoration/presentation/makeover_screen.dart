import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/game_controller.dart';
import '../../../core/art/palette.dart';
import '../../../core/art/scenes.dart';
import '../../../core/art/scenes_more.dart';
import '../../../core/engine/enums.dart';
import '../../../ui/widgets/art_widgets.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../../progression/data/properties.dart';
import '../data/decor_catalog.dart';
import '../domain/placed_decor.dart';

/// Hotel Makeover: drag furniture into a room or area, tap to recolour.
class MakeoverScreen extends ConsumerStatefulWidget {
  const MakeoverScreen({super.key, this.area});
  final String? area;
  @override
  ConsumerState<MakeoverScreen> createState() => _MakeoverScreenState();
}

class _MakeoverScreenState extends ConsumerState<MakeoverScreen> {
  late String _area = widget.area ?? 'lobby';
  String? _selected;
  DecorCategory? _category;
  final _stageKey = GlobalKey();

  static const double _dragSize = 90;

  List<(String, String)> _areas(HotelState h) => [
    ('lobby', 'Lobby'),
    for (final r in h.rooms)
      if (r.roomState != RoomState.locked) (r.roomId, 'Room ${r.roomNumber}'),
    if (h.facilityUnlocked(FacilityId.restaurant)) ('restaurant', 'Restaurant'),
    if (h.facilityUnlocked(FacilityId.garden)) ('garden', 'Garden'),
    if (h.facilityUnlocked(FacilityId.pool)) ('pool', 'Pool'),
  ];

  CustomPainter _painter(HotelState h, PropertyDef prop) {
    final room = h.room(_area);
    if (room != null) {
      return RoomInteriorPainter(
        type: room.roomType,
        roomLevel: h.upgradeLevel(UpgradeTarget.guestRooms),
        bedLevel: h.upgradeLevel(UpgradeTarget.beds),
        furnitureLevel: h.upgradeLevel(UpgradeTarget.furniture),
      );
    }
    return switch (_area) {
      'restaurant' => RestaurantPainter(
        level: h.upgradeLevel(UpgradeTarget.restaurant),
      ),
      'garden' => GardenPainter(
        level: h.upgradeLevel(UpgradeTarget.garden),
        scenery: prop.scenery,
      ),
      'pool' => PoolPainter(
        level: h.upgradeLevel(UpgradeTarget.pool),
        scenery: prop.scenery,
      ),
      _ => LobbyPainter(
        level: h.upgradeLevel(UpgradeTarget.reception),
        accent: Color(prop.accent),
        wall: Color(prop.wall),
      ),
    };
  }

  /// Global drop point → (x, y) in 0..1 of the stage (bottom-centre anchor).
  Offset? _toStage(Offset globalTopLeft) {
    final box = _stageKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return null;
    final local = box.globalToLocal(
      globalTopLeft + const Offset(_dragSize / 2, _dragSize),
    );
    return Offset(local.dx / box.size.width, local.dy / box.size.height);
  }

  @override
  Widget build(BuildContext context) {
    final gs = ref.watch(gameProvider);
    final h = gs.hotel;
    final prop = propertyById(gs.activePropertyId);
    final placed = h.decor[_area] ?? const <PlacedDecor>[];
    final stars = gs.progress.stars;
    final catalog = decorCatalog
        .where((d) => _category == null || d.category == _category)
        .toList();

    return Scaffold(
      backgroundColor: Palette.paper,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 48,
              child: Row(
                children: [
                  const SizedBox(width: 6),
                  Bouncy(
                    key: const Key('makeover_back'),
                    semantics: 'Back',
                    onTap: () => context.go(
                      h.room(_area) != null ? '/hotel/room/$_area' : '/',
                    ),
                    child: const GlyphIcon(Glyph.back, size: 34),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Makeover',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: Palette.ink,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (final (id, label) in _areas(h))
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 3,
                              vertical: 6,
                            ),
                            child: ChoiceChip(
                              key: Key('area_$id'),
                              label: Text(label),
                              selected: id == _area,
                              selectedColor: Palette.yellow,
                              onSelected: (_) => setState(() {
                                _area = id;
                                _selected = null;
                              }),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, c) {
                  var w = c.maxWidth;
                  var hh = w * kSceneH / kSceneW;
                  if (hh > c.maxHeight) {
                    hh = c.maxHeight;
                    w = hh * kSceneW / kSceneH;
                  }
                  final s = w / kSceneW;
                  return Center(
                    child: SizedBox(
                      key: _stageKey,
                      width: w,
                      height: hh,
                      child: DragTarget<DragItem>(
                        onWillAcceptWithDetails: (d) =>
                            d.data.kind == 'newDecor' ||
                            d.data.kind == 'placedDecor',
                        onAcceptWithDetails: (d) {
                          final p = _toStage(d.offset);
                          if (p == null) return;
                          if (d.data.kind == 'newDecor') {
                            ref.act(
                              (e) =>
                                  e.placeDecor(_area, d.data.id!, p.dx, p.dy),
                            );
                          } else {
                            ref.act(
                              (e) => e.moveDecor(_area, d.data.id!, p.dx, p.dy),
                            );
                          }
                        },
                        builder: (context, cand, _) => Stack(
                          clipBehavior: Clip.hardEdge,
                          children: [
                            Positioned.fill(
                              child: CustomPaint(painter: _painter(h, prop)),
                            ),
                            for (final pd in placed)
                              if (decorById(pd.itemId) case final def?)
                                Positioned(
                                  left: pd.x * w - 90 * s,
                                  top: pd.y * hh - 180 * s,
                                  width: 180 * s,
                                  height: 180 * s,
                                  child: Draggable<DragItem>(
                                    data: DragItem.id('placedDecor', pd.uid),
                                    feedback: DecorIcon(
                                      def.kind,
                                      Color(
                                        def.variants[pd.variant %
                                            def.variants.length],
                                      ),
                                      size: _dragSize,
                                    ),
                                    childWhenDragging: const SizedBox.shrink(),
                                    child: GestureDetector(
                                      key: Key('placed_${pd.uid}'),
                                      onTap: () => setState(
                                        () => _selected = _selected == pd.uid
                                            ? null
                                            : pd.uid,
                                      ),
                                      child: DecorIcon(
                                        def.kind,
                                        Color(
                                          def.variants[pd.variant %
                                              def.variants.length],
                                        ),
                                        size: 180 * s,
                                        selected: _selected == pd.uid,
                                      ),
                                    ),
                                  ),
                                ),
                            if (cand.isNotEmpty)
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: Container(
                                    color: Palette.yellow.withValues(
                                      alpha: .12,
                                    ),
                                  ),
                                ),
                              ),
                            if (_selected != null &&
                                placed.any((p) => p.uid == _selected))
                              Positioned(
                                right: 8,
                                top: 8,
                                child: PaperCard(
                                  padding: const EdgeInsets.all(6),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      StoryButton(
                                        key: const Key('btn_recolor'),
                                        label: 'Colour',
                                        compact: true,
                                        color: Palette.lavender,
                                        icon: const GlyphIcon(
                                          Glyph.paint,
                                          size: 22,
                                        ),
                                        onTap: () => ref.act(
                                          (e) =>
                                              e.recolorDecor(_area, _selected!),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      StoryButton(
                                        key: const Key('btn_remove'),
                                        label: 'Put away',
                                        compact: true,
                                        color: Palette.wall,
                                        onTap: () {
                                          ref.act(
                                            (e) => e.removeDecor(
                                              _area,
                                              _selected!,
                                            ),
                                          );
                                          setState(() => _selected = null);
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              height: 112,
              color: Palette.wall,
              child: Row(
                children: [
                  SizedBox(
                    width: 120,
                    child: ListView(
                      children: [
                        for (final cat in [null, ...DecorCategory.values])
                          Padding(
                            padding: const EdgeInsets.all(2),
                            child: ChoiceChip(
                              visualDensity: VisualDensity.compact,
                              label: Text(
                                cat == null
                                    ? 'All'
                                    : cat.name[0].toUpperCase() +
                                          cat.name.substring(1),
                              ),
                              selected: _category == cat,
                              selectedColor: Palette.yellow,
                              onSelected: (_) =>
                                  setState(() => _category = cat),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (final d in catalog)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 4,
                            ),
                            child: Column(
                              children: [
                                stars >= d.unlockStars
                                    ? Draggable<DragItem>(
                                        key: Key('decor_${d.id}'),
                                        data: DragItem.id('newDecor', d.id),
                                        feedback: DecorIcon(
                                          d.kind,
                                          Color(d.variants.first),
                                          size: _dragSize,
                                        ),
                                        child: DecorIcon(
                                          d.kind,
                                          Color(d.variants.first),
                                          size: 70,
                                        ),
                                      )
                                    : Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Opacity(
                                            opacity: .35,
                                            child: DecorIcon(
                                              d.kind,
                                              Color(d.variants.first),
                                              size: 70,
                                            ),
                                          ),
                                          Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const GlyphIcon(
                                                Glyph.star,
                                                size: 22,
                                              ),
                                              Text(
                                                '${d.unlockStars}',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                SizedBox(
                                  width: 84,
                                  child: Text(
                                    d.name,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
