import '../../../core/engine/enums.dart';

/// What a chore target looks like in the scene.
enum SpotKind {
  lounger,
  kidSwimmer,
  puddle,
  umbrellaBase,
  guestSeat,
  toyBasket,
  leaf,
  massageTable,
  slipperMat,
  candle,
  musicPlayer,
  footBathSpot,
  shelfSlot,
  dirtSpot,
  toyShelf,
  toyBox,
  crumbs,
  bookShelf,
  playKid,
  ballPit,
  flowerBed,
  path,
  pot,
  lanternHook,
  fountain,
  partyTable,
  balloonPost,
  cakeStand,
  garlandPost,
  drinkTray,
  // maintenance
  faucet,
  lamp,
  chair,
  window,
  dispenser,
  elevatorPanel,
  doorHinge,
  plant,
}

class ChoreTarget {
  const ChoreTarget(this.spot, this.x, this.y, {this.item, this.taps = 1});

  final SpotKind spot;

  /// Position in the scene (0..1).
  final double x;
  final double y;

  /// Item to drop here; null means "tap/swipe it".
  final ItemType? item;

  /// Taps needed for tap targets.
  final int taps;

  bool get isTap => item == null;
}

class ChoreDef {
  const ChoreDef({
    required this.id,
    required this.facility,
    required this.title,
    required this.icon,
    required this.targets,
  });

  final String id;
  final FacilityId facility;
  final String title;
  final ItemType icon;
  final List<ChoreTarget> targets;

  /// Items offered in the tray for this chore.
  List<ItemType> get trayItems =>
      targets.map((t) => t.item).whereType<ItemType>().toSet().toList();
}

const List<ChoreDef> choreCatalog = [
  // ---------------- Lobby ----------------
  ChoreDef(
    id: 'welcome_drinks',
    facility: FacilityId.lobby,
    title: 'Welcome drinks',
    icon: ItemType.juice,
    targets: [
      ChoreTarget(SpotKind.drinkTray, .38, .62, item: ItemType.juice),
      ChoreTarget(SpotKind.drinkTray, .46, .62, item: ItemType.juice),
      ChoreTarget(SpotKind.drinkTray, .54, .62, item: ItemType.water),
    ],
  ),
  ChoreDef(
    id: 'tidy_lobby',
    facility: FacilityId.lobby,
    title: 'Tidy the lobby',
    icon: ItemType.broom,
    targets: [
      ChoreTarget(SpotKind.crumbs, .25, .85),
      ChoreTarget(SpotKind.crumbs, .5, .9),
      ChoreTarget(SpotKind.leaf, .72, .86),
      ChoreTarget(SpotKind.pot, .12, .7, item: ItemType.flower),
    ],
  ),
  // ---------------- Pool ----------------
  ChoreDef(
    id: 'pool_towels',
    facility: FacilityId.pool,
    title: 'Pool towels',
    icon: ItemType.towel,
    targets: [
      ChoreTarget(SpotKind.lounger, .14, .76, item: ItemType.towel),
      ChoreTarget(SpotKind.lounger, .3, .8, item: ItemType.towel),
      ChoreTarget(SpotKind.lounger, .72, .8, item: ItemType.towel),
      ChoreTarget(SpotKind.lounger, .88, .76, item: ItemType.towel),
    ],
  ),
  ChoreDef(
    id: 'floaties',
    facility: FacilityId.pool,
    title: 'Hand out floaties',
    icon: ItemType.floatie,
    targets: [
      ChoreTarget(SpotKind.kidSwimmer, .38, .55, item: ItemType.floatie),
      ChoreTarget(SpotKind.kidSwimmer, .52, .6, item: ItemType.floatie),
      ChoreTarget(SpotKind.kidSwimmer, .64, .54, item: ItemType.floatie),
    ],
  ),
  ChoreDef(
    id: 'loungers',
    facility: FacilityId.pool,
    title: 'Straighten loungers',
    icon: ItemType.towel,
    targets: [
      ChoreTarget(SpotKind.lounger, .14, .76, taps: 2),
      ChoreTarget(SpotKind.lounger, .3, .8, taps: 2),
      ChoreTarget(SpotKind.lounger, .72, .8, taps: 2),
      ChoreTarget(SpotKind.lounger, .88, .76, taps: 2),
    ],
  ),
  ChoreDef(
    id: 'umbrellas',
    facility: FacilityId.pool,
    title: 'Put up umbrellas',
    icon: ItemType.umbrella,
    targets: [
      ChoreTarget(SpotKind.umbrellaBase, .22, .7, item: ItemType.umbrella),
      ChoreTarget(SpotKind.umbrellaBase, .8, .7, item: ItemType.umbrella),
      ChoreTarget(SpotKind.umbrellaBase, .5, .86, item: ItemType.umbrella),
    ],
  ),
  ChoreDef(
    id: 'pool_drinks',
    facility: FacilityId.pool,
    title: 'Poolside drinks',
    icon: ItemType.juice,
    targets: [
      ChoreTarget(SpotKind.guestSeat, .14, .7, item: ItemType.juice),
      ChoreTarget(SpotKind.guestSeat, .88, .7, item: ItemType.water),
      ChoreTarget(SpotKind.guestSeat, .3, .74, item: ItemType.juice),
    ],
  ),
  ChoreDef(
    id: 'pool_toys',
    facility: FacilityId.pool,
    title: 'Tidy pool toys',
    icon: ItemType.poolToy,
    targets: [
      ChoreTarget(SpotKind.toyBasket, .06, .88, item: ItemType.poolToy),
      ChoreTarget(SpotKind.toyBasket, .06, .88, item: ItemType.ball),
      ChoreTarget(SpotKind.toyBasket, .06, .88, item: ItemType.floatie),
      ChoreTarget(SpotKind.puddle, .6, .9),
    ],
  ),
  ChoreDef(
    id: 'skim_pool',
    facility: FacilityId.pool,
    title: 'Clean the pool',
    icon: ItemType.net,
    targets: [
      ChoreTarget(SpotKind.leaf, .35, .5),
      ChoreTarget(SpotKind.leaf, .48, .62),
      ChoreTarget(SpotKind.leaf, .6, .48),
      ChoreTarget(SpotKind.leaf, .7, .6),
      ChoreTarget(SpotKind.puddle, .2, .9),
    ],
  ),
  // ---------------- Spa ----------------
  ChoreDef(
    id: 'spa_towels',
    facility: FacilityId.spa,
    title: 'Spa towels',
    icon: ItemType.towel,
    targets: [
      ChoreTarget(SpotKind.shelfSlot, .12, .42, item: ItemType.towel),
      ChoreTarget(SpotKind.shelfSlot, .2, .42, item: ItemType.towel),
      ChoreTarget(SpotKind.massageTable, .5, .7, item: ItemType.towel),
    ],
  ),
  ChoreDef(
    id: 'slippers',
    facility: FacilityId.spa,
    title: 'Slippers in a row',
    icon: ItemType.slippers,
    targets: [
      ChoreTarget(SpotKind.slipperMat, .3, .9, item: ItemType.slippers),
      ChoreTarget(SpotKind.slipperMat, .42, .9, item: ItemType.slippers),
      ChoreTarget(SpotKind.slipperMat, .54, .9, item: ItemType.slippers),
    ],
  ),
  ChoreDef(
    id: 'massage_room',
    facility: FacilityId.spa,
    title: 'Prepare the relax room',
    icon: ItemType.spaOil,
    targets: [
      ChoreTarget(SpotKind.massageTable, .5, .7, item: ItemType.towel),
      ChoreTarget(SpotKind.massageTable, .44, .64, item: ItemType.pillow),
      ChoreTarget(SpotKind.musicPlayer, .82, .5),
      ChoreTarget(SpotKind.shelfSlot, .78, .64, item: ItemType.spaOil),
    ],
  ),
  ChoreDef(
    id: 'candles',
    facility: FacilityId.spa,
    title: 'Calm lights',
    icon: ItemType.candle,
    targets: [
      ChoreTarget(SpotKind.candle, .3, .5),
      ChoreTarget(SpotKind.candle, .5, .46),
      ChoreTarget(SpotKind.candle, .7, .5),
      ChoreTarget(SpotKind.musicPlayer, .82, .5),
    ],
  ),
  ChoreDef(
    id: 'foot_spa',
    facility: FacilityId.spa,
    title: 'Warm foot bath',
    icon: ItemType.footBath,
    targets: [
      ChoreTarget(SpotKind.footBathSpot, .26, .84, item: ItemType.water),
      ChoreTarget(SpotKind.footBathSpot, .26, .84, item: ItemType.flower),
      ChoreTarget(SpotKind.slipperMat, .38, .9, item: ItemType.slippers),
    ],
  ),
  ChoreDef(
    id: 'spa_products',
    facility: FacilityId.spa,
    title: 'Spa shelf',
    icon: ItemType.spaOil,
    targets: [
      ChoreTarget(SpotKind.shelfSlot, .7, .4, item: ItemType.spaOil),
      ChoreTarget(SpotKind.shelfSlot, .78, .4, item: ItemType.soapBottle),
      ChoreTarget(SpotKind.shelfSlot, .86, .4, item: ItemType.spaOil),
    ],
  ),
  ChoreDef(
    id: 'clean_spa',
    facility: FacilityId.spa,
    title: 'Clean the spa',
    icon: ItemType.sponge,
    targets: [
      ChoreTarget(SpotKind.dirtSpot, .2, .86),
      ChoreTarget(SpotKind.dirtSpot, .5, .9),
      ChoreTarget(SpotKind.dirtSpot, .8, .86),
      ChoreTarget(SpotKind.puddle, .64, .9),
    ],
  ),
  // ---------------- Playroom ----------------
  ChoreDef(
    id: 'organize_toys',
    facility: FacilityId.playroom,
    title: 'Toys on the shelf',
    icon: ItemType.toys,
    targets: [
      ChoreTarget(SpotKind.toyShelf, .12, .36, item: ItemType.toys),
      ChoreTarget(SpotKind.toyShelf, .2, .36, item: ItemType.ball),
      ChoreTarget(SpotKind.toyShelf, .12, .52, item: ItemType.blocks),
      ChoreTarget(SpotKind.toyShelf, .2, .52, item: ItemType.toys),
    ],
  ),
  ChoreDef(
    id: 'refill_toybox',
    facility: FacilityId.playroom,
    title: 'Fill the toy box',
    icon: ItemType.blocks,
    targets: [
      ChoreTarget(SpotKind.toyBox, .78, .84, item: ItemType.blocks),
      ChoreTarget(SpotKind.toyBox, .78, .84, item: ItemType.blocks),
      ChoreTarget(SpotKind.toyBox, .78, .84, item: ItemType.toys),
    ],
  ),
  ChoreDef(
    id: 'clean_play',
    facility: FacilityId.playroom,
    title: 'Sweep up crumbs',
    icon: ItemType.broom,
    targets: [
      ChoreTarget(SpotKind.crumbs, .3, .88),
      ChoreTarget(SpotKind.crumbs, .5, .92),
      ChoreTarget(SpotKind.crumbs, .66, .86),
      ChoreTarget(SpotKind.dirtSpot, .45, .74),
    ],
  ),
  ChoreDef(
    id: 'arrange_books',
    facility: FacilityId.playroom,
    title: 'Books on the shelf',
    icon: ItemType.book,
    targets: [
      ChoreTarget(SpotKind.bookShelf, .88, .36, item: ItemType.book),
      ChoreTarget(SpotKind.bookShelf, .94, .36, item: ItemType.book),
      ChoreTarget(SpotKind.bookShelf, .88, .5, item: ItemType.book),
      ChoreTarget(SpotKind.bookShelf, .94, .5, item: ItemType.book),
    ],
  ),
  ChoreDef(
    id: 'help_play',
    facility: FacilityId.playroom,
    title: 'Play with the kids',
    icon: ItemType.crayons,
    targets: [
      ChoreTarget(SpotKind.playKid, .36, .72, item: ItemType.crayons),
      ChoreTarget(SpotKind.playKid, .52, .74, item: ItemType.blocks),
      ChoreTarget(SpotKind.playKid, .66, .72, taps: 2),
    ],
  ),
  ChoreDef(
    id: 'ball_pit',
    facility: FacilityId.playroom,
    title: 'Ball pit',
    icon: ItemType.ball,
    targets: [
      ChoreTarget(SpotKind.ballPit, .5, .82, item: ItemType.ball),
      ChoreTarget(SpotKind.ballPit, .5, .82, item: ItemType.ball),
      ChoreTarget(SpotKind.ballPit, .5, .82, item: ItemType.ball),
      ChoreTarget(SpotKind.crumbs, .28, .9),
    ],
  ),
  // ---------------- Garden ----------------
  ChoreDef(
    id: 'water_plants',
    facility: FacilityId.garden,
    title: 'Water the plants',
    icon: ItemType.wateringCan,
    targets: [
      ChoreTarget(SpotKind.flowerBed, .14, .8, item: ItemType.wateringCan),
      ChoreTarget(SpotKind.flowerBed, .34, .84, item: ItemType.wateringCan),
      ChoreTarget(SpotKind.flowerBed, .66, .84, item: ItemType.wateringCan),
      ChoreTarget(SpotKind.flowerBed, .86, .8, item: ItemType.wateringCan),
    ],
  ),
  ChoreDef(
    id: 'sweep_paths',
    facility: FacilityId.garden,
    title: 'Sweep the path',
    icon: ItemType.broom,
    targets: [
      ChoreTarget(SpotKind.leaf, .4, .9),
      ChoreTarget(SpotKind.leaf, .5, .82),
      ChoreTarget(SpotKind.leaf, .58, .92),
      ChoreTarget(SpotKind.leaf, .46, .74),
      ChoreTarget(SpotKind.leaf, .54, .7),
    ],
  ),
  ChoreDef(
    id: 'arrange_flowers',
    facility: FacilityId.garden,
    title: 'Flowers in pots',
    icon: ItemType.flower,
    targets: [
      ChoreTarget(SpotKind.pot, .24, .66, item: ItemType.flower),
      ChoreTarget(SpotKind.pot, .5, .6, item: ItemType.flower),
      ChoreTarget(SpotKind.pot, .76, .66, item: ItemType.flower),
    ],
  ),
  ChoreDef(
    id: 'decorate_garden',
    facility: FacilityId.garden,
    title: 'Garden lanterns',
    icon: ItemType.lantern,
    targets: [
      ChoreTarget(SpotKind.lanternHook, .2, .38, item: ItemType.lantern),
      ChoreTarget(SpotKind.lanternHook, .5, .32, item: ItemType.lantern),
      ChoreTarget(SpotKind.lanternHook, .8, .38, item: ItemType.lantern),
    ],
  ),
  ChoreDef(
    id: 'fountain',
    facility: FacilityId.garden,
    title: 'Shiny fountain',
    icon: ItemType.sponge,
    targets: [
      ChoreTarget(SpotKind.fountain, .5, .62, taps: 3),
      ChoreTarget(SpotKind.leaf, .44, .7),
      ChoreTarget(SpotKind.leaf, .58, .68),
    ],
  ),
  // ---------------- Rooftop ----------------
  ChoreDef(
    id: 'birthday_party',
    facility: FacilityId.rooftop,
    title: 'Birthday party',
    icon: ItemType.cake,
    targets: [
      ChoreTarget(SpotKind.balloonPost, .14, .5, item: ItemType.balloon),
      ChoreTarget(SpotKind.balloonPost, .86, .5, item: ItemType.balloon),
      ChoreTarget(SpotKind.garlandPost, .5, .22, item: ItemType.garland),
      ChoreTarget(SpotKind.cakeStand, .5, .66, item: ItemType.cake),
    ],
  ),
  ChoreDef(
    id: 'decorate_tables',
    facility: FacilityId.rooftop,
    title: 'Decorate tables',
    icon: ItemType.tablecloth,
    targets: [
      ChoreTarget(SpotKind.partyTable, .28, .72, item: ItemType.tablecloth),
      ChoreTarget(SpotKind.partyTable, .72, .72, item: ItemType.tablecloth),
      ChoreTarget(SpotKind.partyTable, .28, .66, item: ItemType.flower),
      ChoreTarget(SpotKind.partyTable, .72, .66, item: ItemType.flower),
    ],
  ),
  ChoreDef(
    id: 'party_food',
    facility: FacilityId.rooftop,
    title: 'Party food',
    icon: ItemType.cookies,
    targets: [
      ChoreTarget(SpotKind.partyTable, .24, .66, item: ItemType.sandwich),
      ChoreTarget(SpotKind.partyTable, .32, .66, item: ItemType.cookies),
      ChoreTarget(SpotKind.partyTable, .68, .66, item: ItemType.fruit),
      ChoreTarget(SpotKind.partyTable, .76, .66, item: ItemType.juice),
    ],
  ),
  ChoreDef(
    id: 'celebrate',
    facility: FacilityId.rooftop,
    title: 'Celebrate!',
    icon: ItemType.balloon,
    targets: [
      ChoreTarget(SpotKind.playKid, .36, .8, taps: 2),
      ChoreTarget(SpotKind.playKid, .5, .82, taps: 2),
      ChoreTarget(SpotKind.playKid, .64, .8, taps: 2),
    ],
  ),
  // ---------------- Laundry ----------------
  ChoreDef(
    id: 'restock_supplies',
    facility: FacilityId.laundry,
    title: 'Restock toiletries',
    icon: ItemType.toiletryBox,
    targets: [
      ChoreTarget(SpotKind.shelfSlot, .82, .3, item: ItemType.soap),
      ChoreTarget(SpotKind.shelfSlot, .9, .3, item: ItemType.soap),
      ChoreTarget(SpotKind.shelfSlot, .82, .46, item: ItemType.toiletPaper),
      ChoreTarget(SpotKind.shelfSlot, .9, .46, item: ItemType.toiletPaper),
    ],
  ),
];

/// Maintenance mini-games reuse the same target engine.
const Map<IssueKind, List<ChoreTarget>> issueSteps = {
  IssueKind.leakyTap: [
    ChoreTarget(SpotKind.faucet, .5, .5, item: ItemType.spanner),
    ChoreTarget(SpotKind.faucet, .5, .5, taps: 3),
  ],
  IssueKind.bulb: [ChoreTarget(SpotKind.lamp, .5, .42, item: ItemType.bulb)],
  IssueKind.brokenChair: [
    ChoreTarget(SpotKind.chair, .5, .6, item: ItemType.glue),
    ChoreTarget(SpotKind.chair, .5, .6, taps: 2),
  ],
  IssueKind.dirtyWindow: [
    ChoreTarget(SpotKind.window, .38, .4, item: ItemType.sponge),
    ChoreTarget(SpotKind.window, .5, .34, item: ItemType.sponge),
    ChoreTarget(SpotKind.window, .62, .44, item: ItemType.sponge),
  ],
  IssueKind.soapDispenser: [
    ChoreTarget(SpotKind.dispenser, .5, .5, item: ItemType.soapBottle),
  ],
  IssueKind.elevator: [
    ChoreTarget(SpotKind.elevatorPanel, .5, .5, item: ItemType.toolbox),
    ChoreTarget(SpotKind.elevatorPanel, .5, .5, taps: 3),
  ],
  IssueKind.poolCleaning: [
    ChoreTarget(SpotKind.leaf, .36, .56, item: ItemType.net),
    ChoreTarget(SpotKind.leaf, .5, .64, item: ItemType.net),
    ChoreTarget(SpotKind.leaf, .64, .54, item: ItemType.net),
  ],
  IssueKind.plants: [
    ChoreTarget(SpotKind.plant, .3, .62, item: ItemType.wateringCan),
    ChoreTarget(SpotKind.plant, .5, .62, item: ItemType.wateringCan),
    ChoreTarget(SpotKind.plant, .7, .62, item: ItemType.wateringCan),
  ],
  IssueKind.squeakyDoor: [
    ChoreTarget(SpotKind.doorHinge, .5, .5, item: ItemType.oilCan),
    ChoreTarget(SpotKind.doorHinge, .5, .5, taps: 2),
  ],
};

const Map<IssueKind, String> issueTitles = {
  IssueKind.leakyTap: 'Drippy tap',
  IssueKind.bulb: 'Light bulb',
  IssueKind.brokenChair: 'Wobbly chair',
  IssueKind.dirtyWindow: 'Dirty window',
  IssueKind.soapDispenser: 'Empty soap dispenser',
  IssueKind.elevator: 'Elevator buttons',
  IssueKind.poolCleaning: 'Leaves in the pool',
  IssueKind.plants: 'Thirsty plants',
  IssueKind.squeakyDoor: 'Squeaky door',
};

/// Tools offered in the workshop tray.
const List<ItemType> toolTray = [
  ItemType.spanner,
  ItemType.bulb,
  ItemType.glue,
  ItemType.sponge,
  ItemType.soapBottle,
  ItemType.toolbox,
  ItemType.net,
  ItemType.wateringCan,
  ItemType.oilCan,
];

/// Which issues happen where.
const Map<IssueKind, FacilityId?> issueHome = {
  IssueKind.leakyTap: null,
  IssueKind.bulb: null,
  IssueKind.brokenChair: null,
  IssueKind.dirtyWindow: null,
  IssueKind.soapDispenser: null,
  IssueKind.squeakyDoor: null,
  IssueKind.elevator: FacilityId.lobby,
  IssueKind.poolCleaning: FacilityId.pool,
  IssueKind.plants: FacilityId.garden,
};

ChoreDef? choreById(String id) {
  for (final c in choreCatalog) {
    if (c.id == id) return c;
  }
  return null;
}

List<ChoreDef> choresFor(FacilityId f) =>
    choreCatalog.where((c) => c.facility == f).toList();
