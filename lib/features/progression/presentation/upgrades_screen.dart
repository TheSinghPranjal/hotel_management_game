import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/game_controller.dart';
import '../../../core/art/palette.dart';
import '../../../core/art/scenes.dart';
import '../../../core/art/scenes_more.dart';
import '../../../core/engine/enums.dart';
import '../../hotel_world/domain/game_engine.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../../../ui/widgets/art_widgets.dart';
import '../data/properties.dart';
import '../domain/hotel_upgrade_manager.dart';

/// Make the hotel prettier: each upgrade visibly changes a place.
class UpgradesScreen extends ConsumerWidget {
  const UpgradesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gs = ref.watch(gameProvider);
    final h = gs.hotel;
    final p = gs.progress;
    return Container(
      color: Palette.paper,
      padding: const EdgeInsets.all(8),
      child: GridView.extent(
        maxCrossAxisExtent: 260,
        childAspectRatio: 1.05,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        children: [
          for (final u in upgradeCatalog)
            _UpgradeCard(
              def: u,
              hotel: h,
              coins: p.coins,
              stars: p.stars,
              prop: propertyById(gs.activePropertyId),
            ),
        ],
      ),
    );
  }
}

class _UpgradeCard extends ConsumerWidget {
  const _UpgradeCard({
    required this.def,
    required this.hotel,
    required this.coins,
    required this.stars,
    required this.prop,
  });
  final UpgradeDef def;
  final HotelState hotel;
  final int coins;
  final int stars;
  final PropertyDef prop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final level = hotel.upgradeLevel(def.target);
    final reason = GameEngine.upgrades.canBuy(
      hotel,
      def.target,
      coins: coins,
      stars: stars,
    );
    final maxed = level >= HotelUpgradeManager.maxLevel;
    return PaperCard(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  def.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Palette.ink,
                  ),
                ),
              ),
              for (var i = 0; i < HotelUpgradeManager.maxLevel; i++)
                GlyphIcon(
                  Glyph.star,
                  size: 20,
                  color: i < level ? Palette.yellow : Palette.wall,
                ),
            ],
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                child: CustomPaint(
                  key: ValueKey(level),
                  size: Size.infinite,
                  painter: _preview(def.target, level),
                ),
              ),
            ),
          ),
          Text(
            maxed ? 'All done — beautiful!' : 'Next: ${def.levels[level]}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12.5, color: Palette.ink),
          ),
          const SizedBox(height: 4),
          if (!maxed)
            StoryButton(
              key: Key('buy_${def.target.name}'),
              compact: true,
              enabled: reason == null,
              label: reason == Hint.notUnlocked
                  ? 'Opens later'
                  : '${def.costFor(level + 1)}  ·  ${def.starsFor(level + 1)}★',
              icon: const GlyphIcon(Glyph.coin, size: 20),
              color: Palette.yellow,
              onTap: () => ref.act((e) => e.buyUpgrade(def.target)),
            ),
        ],
      ),
    );
  }

  CustomPainter _preview(UpgradeTarget t, int level) => switch (t) {
    UpgradeTarget.reception => LobbyPainter(
      level: level,
      accent: Color(prop.accent),
      wall: Color(prop.wall),
    ),
    UpgradeTarget.guestRooms => RoomInteriorPainter(
      type: RoomType.standard,
      roomLevel: level,
    ),
    UpgradeTarget.beds => RoomInteriorPainter(
      type: RoomType.deluxe,
      bedLevel: level,
    ),
    UpgradeTarget.furniture => RoomInteriorPainter(
      type: RoomType.family,
      furnitureLevel: level,
    ),
    UpgradeTarget.restaurant => RestaurantPainter(level: level),
    UpgradeTarget.kitchen => RestaurantPainter(kitchenLevel: level),
    UpgradeTarget.pool => PoolPainter(level: level, scenery: prop.scenery),
    UpgradeTarget.spa => SpaPainter(level: level),
    UpgradeTarget.playroom => PlayroomPainter(level: level),
    UpgradeTarget.laundry => LaundryPainter(level: level),
    UpgradeTarget.garden => GardenPainter(level: level, scenery: prop.scenery),
    UpgradeTarget.exterior => ExteriorPainter(property: prop, level: level),
  };
}
