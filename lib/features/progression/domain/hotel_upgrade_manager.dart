import '../../../core/engine/enums.dart';
import '../../hotel_world/domain/hotel_state.dart';

class UpgradeDef {
  const UpgradeDef(
    this.target,
    this.title,
    this.baseCost,
    this.starGate,
    this.levels,
  );
  final UpgradeTarget target;
  final String title;
  final int baseCost;
  final int starGate;

  /// What each level adds (shown on the upgrade card).
  final List<String> levels;

  int costFor(int level) => baseCost * level;
  int starsFor(int level) => starGate * level;
}

const List<UpgradeDef> upgradeCatalog = [
  UpgradeDef(UpgradeTarget.reception, 'Reception', 60, 20, [
    'Flowers & lamp',
    'Carved wooden desk',
    'Chandelier & rug',
  ]),
  UpgradeDef(UpgradeTarget.guestRooms, 'Guest rooms', 80, 25, [
    'Curtains & rug',
    'Big window',
    'Wall art & plants',
  ]),
  UpgradeDef(UpgradeTarget.beds, 'Beds', 70, 25, [
    'Patchwork quilt',
    'Canopy headboard',
    'Four-poster beds',
  ]),
  UpgradeDef(UpgradeTarget.furniture, 'Furniture', 70, 30, [
    'Armchair',
    'Sofa',
    'Bookshelf & warm lamps',
  ]),
  UpgradeDef(UpgradeTarget.restaurant, 'Restaurant', 80, 30, [
    'Tablecloths',
    'Hanging lamps',
    'Flower centrepieces',
  ]),
  UpgradeDef(UpgradeTarget.kitchen, 'Kitchen', 60, 30, [
    'Copper pans',
    'Herb pots',
    'Big stove',
  ]),
  UpgradeDef(UpgradeTarget.pool, 'Pool', 90, 40, [
    'Striped umbrellas',
    "Kids' slide",
    'Palm planters',
  ]),
  UpgradeDef(UpgradeTarget.spa, 'Spa', 90, 45, [
    'Lanterns',
    'Bamboo screen',
    'Water feature',
  ]),
  UpgradeDef(UpgradeTarget.playroom, 'Playroom', 70, 45, [
    'Rainbow rug',
    'Little slide',
    'Treehouse corner',
  ]),
  UpgradeDef(UpgradeTarget.laundry, 'Laundry', 50, 20, [
    'Bigger basket',
    'Second shelf',
    'Shiny machines',
  ]),
  UpgradeDef(UpgradeTarget.garden, 'Garden', 80, 50, [
    'Bench',
    'Rose arch',
    'Gazebo',
  ]),
  UpgradeDef(UpgradeTarget.exterior, 'Hotel outside', 100, 50, [
    'Window boxes',
    'Striped awning',
    'Flags & lights',
  ]),
];

UpgradeDef upgradeDef(UpgradeTarget t) =>
    upgradeCatalog.firstWhere((u) => u.target == t);

/// Which facility must be open before an upgrade makes sense.
const Map<UpgradeTarget, FacilityId> upgradeNeeds = {
  UpgradeTarget.restaurant: FacilityId.restaurant,
  UpgradeTarget.kitchen: FacilityId.restaurant,
  UpgradeTarget.pool: FacilityId.pool,
  UpgradeTarget.spa: FacilityId.spa,
  UpgradeTarget.playroom: FacilityId.playroom,
  UpgradeTarget.laundry: FacilityId.laundry,
  UpgradeTarget.garden: FacilityId.garden,
};

class HotelUpgradeManager {
  const HotelUpgradeManager();

  static const int maxLevel = 3;

  /// Checks the purchase against [coins]/[stars]; the engine deducts coins.
  Hint? canBuy(
    HotelState s,
    UpgradeTarget t, {
    required int coins,
    required int stars,
  }) {
    final need = upgradeNeeds[t];
    if (need != null && !s.facilityUnlocked(need)) return Hint.notUnlocked;
    final level = s.upgradeLevel(t);
    if (level >= maxLevel) return Hint.maxLevel;
    final def = upgradeDef(t);
    if (stars < def.starsFor(level + 1)) return Hint.notEnoughStars;
    if (coins < def.costFor(level + 1)) return Hint.notEnoughCoins;
    return null;
  }

  int nextCost(HotelState s, UpgradeTarget t) =>
      upgradeDef(t).costFor(s.upgradeLevel(t) + 1);

  ActionResult buy(
    HotelState s,
    UpgradeTarget t, {
    required int coins,
    required int stars,
  }) {
    final b = HotelBuilder(s);
    final reason = canBuy(s, t, coins: coins, stars: stars);
    if (reason != null) return b.fail(reason);
    final level = s.upgradeLevel(t) + 1;
    b.upgrades[t] = level;
    b.emit(
      GameEventType.upgradeBought,
      tags: [t.name],
      amount: upgradeDef(t).costFor(level),
    );
    return b.ok();
  }
}
