import '../../../core/engine/enums.dart';
import '../../../core/engine/game_event.dart';
import '../../guests/domain/guest_manager.dart';

enum ObjectiveType {
  greet(GameEventType.greeted, 'Say hello to guests'),
  viewRooms(GameEventType.viewRooms, 'Look at the room board'),
  assignRoom(GameEventType.roomAssigned, 'Choose a room'),
  giveKey(GameEventType.keyGiven, 'Give a room key'),
  checkIn(GameEventType.checkedIn, 'Check in guests'),
  guide(GameEventType.guided, 'Show guests to the elevator'),
  luggage(GameEventType.luggageDelivered, 'Deliver luggage'),
  chore(GameEventType.choreDone, 'Finish a job'),
  checkout(GameEventType.checkedOut, 'Check out guests'),
  happyCheckout(GameEventType.checkedOut, 'Happy goodbyes'),
  bed(GameEventType.bedMade, 'Make beds'),
  towels(GameEventType.towelsHung, 'Hang fresh towels'),
  bathroom(GameEventType.bathroomCleaned, 'Clean bathrooms'),
  toiletries(GameEventType.toiletriesRefilled, 'Refill soap & paper'),
  collectLinen(GameEventType.usedTowelCollected, 'Collect used towels'),
  cleanRoom(GameEventType.roomCleaned, 'Clean rooms'),
  decorate(GameEventType.decorPlaced, 'Decorate'),
  laundryFold(GameEventType.laundryFolded, 'Fold laundry'),
  roomService(GameEventType.roomServiceDelivered, 'Room service'),
  cook(GameEventType.dishCooked, 'Cook'),
  serve(GameEventType.dishServed, 'Serve diners'),
  clearTable(GameEventType.tableCleared, 'Clear tables'),
  washDishes(GameEventType.dishWashed, 'Wash dishes'),
  refillBuffet(GameEventType.buffetRefilled, 'Refill the buffet'),
  fix(GameEventType.issueFixed, 'Fix things'),
  hire(GameEventType.staffHired, 'Hire a helper'),
  assign(GameEventType.staffAssigned, 'Give helpers a job'),
  upgrade(GameEventType.upgradeBought, 'Upgrade the hotel'),
  night(GameEventType.nightPassed, 'Say good night');

  const ObjectiveType(this.event, this.label);
  final GameEventType event;
  final String label;
}

class Objective {
  const Objective(this.type, [this.count = 1, this.filter]);
  final ObjectiveType type;
  final int count;

  /// Must appear in the event's tags (e.g. `family`, `pool:pool_towels`).
  final String? filter;

  bool matches(GameEvent e) {
    if (e.type != type.event) return false;
    if (type == ObjectiveType.happyCheckout && !e.tags.contains('happy')) {
      return false;
    }
    return filter == null || e.tags.contains(filter);
  }
}

class MissionSeeds {
  const MissionSeeds({
    this.arrivals = const [],
    this.stayers = const [],
    this.departing = const [],
    this.dirtyRooms = const [],
    this.diners = const [],
    this.dirtyTables = 0,
    this.dirtyDishes = 0,
    this.emptyBuffet = const [],
    this.issues = const [],
    this.dirtyTowels = 0,
    this.dirtySheets = 0,
  });

  final List<GuestSpawn> arrivals;
  final List<GuestSpawn> stayers;
  final List<GuestSpawn> departing;

  /// Vacant rooms that start messy. `null` = any room type.
  final List<RoomType?> dirtyRooms;
  final List<ItemType> diners;
  final int dirtyTables;
  final int dirtyDishes;
  final List<ItemType> emptyBuffet;
  final List<IssueKind> issues;
  final int dirtyTowels;
  final int dirtySheets;

  int get roomsNeeded =>
      arrivals.length +
      stayers.length +
      departing.length +
      dirtyRooms.length +
      issues.where(isRoomIssue).length;

  static bool isRoomIssue(IssueKind k) =>
      k != IssueKind.elevator &&
      k != IssueKind.poolCleaning &&
      k != IssueKind.plants;
}

class Reward {
  const Reward({required this.coins, this.stars = 3, this.reputation = 3});
  final int coins;
  final int stars;
  final int reputation;
}

enum MissionKind { campaign, story, challenge }

class HotelMission {
  const HotelMission({
    required this.missionId,
    required this.number,
    required this.title,
    required this.location,
    required this.objectives,
    this.seeds = const MissionSeeds(),
    this.sequential = false,
    this.requiredStaff = const [],
    this.extraSupplies = const {},
    required this.reward,
    this.unlockAfter,
    this.tutorial,
    this.story = const [],
    this.kind = MissionKind.campaign,
    this.requiresMissions = 0,
    this.intro = '',
  });

  final String missionId;
  final int number;
  final String title;
  final FacilityId location;
  final List<Objective> objectives;
  final MissionSeeds seeds;
  final bool sequential;
  final List<StaffRole> requiredStaff;
  final Map<ItemType, int> extraSupplies;
  final Reward reward;
  final String? unlockAfter;
  final String? tutorial;
  final List<String> story;
  final MissionKind kind;

  /// Story chapters / challenges unlock after this many campaign missions.
  final int requiresMissions;
  final String intro;

  String get band => switch (number) {
    <= 10 => 'Little Receptionist',
    <= 20 => 'Happy Housekeeping',
    <= 35 => 'Room Service',
    <= 50 => 'Restaurant & Pool',
    <= 65 => 'Hotel Operations',
    <= 80 => 'Resort Management',
    _ => 'Hotel Manager',
  };

  int get guestCount =>
      seeds.arrivals.length + seeds.stayers.length + seeds.departing.length;

  /// Facilities the mission's objectives and seeds rely on.
  Set<FacilityId> get requiredFacilities {
    final f = <FacilityId>{location};
    for (final o in objectives) {
      switch (o.type) {
        case ObjectiveType.laundryFold:
          f.add(FacilityId.laundry);
        case ObjectiveType.cook ||
            ObjectiveType.serve ||
            ObjectiveType.clearTable ||
            ObjectiveType.washDishes ||
            ObjectiveType.refillBuffet:
          f.add(FacilityId.restaurant);
        case ObjectiveType.fix:
          f.add(FacilityId.workshop);
        case ObjectiveType.chore:
          final fac = o.filter?.split(':').first;
          for (final id in FacilityId.values) {
            if (id.name == fac) f.add(id);
          }
        default:
          break;
      }
    }
    if (seeds.diners.isNotEmpty || seeds.dirtyTables > 0) {
      f.add(FacilityId.restaurant);
    }
    for (final i in seeds.issues) {
      if (i == IssueKind.poolCleaning) f.add(FacilityId.pool);
      if (i == IssueKind.plants) f.add(FacilityId.garden);
    }
    // Kitchen-made room-service items need the restaurant.
    const kitchen = {
      'juice',
      'sandwich',
      'fruitBasket',
      'breakfastTray',
      'pancakes',
      'eggs',
      'bread',
      'cereal',
      'coffee',
      'tea',
    };
    final wantsKitchen =
        [
          ...seeds.stayers,
          ...seeds.arrivals,
        ].any((g) => g.requests.any((r) => kitchen.contains(r.name))) ||
        objectives.any(
          (o) =>
              o.type == ObjectiveType.roomService && kitchen.contains(o.filter),
        );
    if (wantsKitchen) f.add(FacilityId.restaurant);
    if (seeds.dirtyTowels + seeds.dirtySheets > 0) f.add(FacilityId.laundry);
    f.remove(FacilityId.rooms);
    return f;
  }

  /// Supplies topped up at mission start so the mission can always finish.
  Map<ItemType, int> get requiredSupplies {
    final cleaning = seeds.dirtyRooms.length + seeds.departing.length;
    final towelReq = [
      ...seeds.stayers,
      ...seeds.arrivals,
    ].expand((g) => g.requests).where((r) => r == ItemType.towel).length;
    final soapReq = [
      ...seeds.stayers,
      ...seeds.arrivals,
    ].expand((g) => g.requests).where((r) => r == ItemType.soap).length;
    final m = <ItemType, int>{
      ItemType.towel: 2 * cleaning + towelReq,
      ItemType.sheet: cleaning,
      ItemType.soap: cleaning + soapReq,
      ItemType.toiletPaper: cleaning,
    };
    extraSupplies.forEach((k, v) => m[k] = (m[k] ?? 0) + v);
    m.removeWhere((k, v) => v <= 0);
    return m;
  }
}
