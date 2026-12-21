import '../../../core/engine/enums.dart';
import '../../../core/engine/game_event.dart';
import '../../../core/engine/items.dart';
import '../../decoration/domain/room_decoration_service.dart';
import '../../facilities/domain/facility_chore_service.dart';
import '../../guests/data/characters.dart';
import '../../guests/domain/guest_manager.dart';
import '../../housekeeping/domain/housekeeping_service.dart';
import '../../laundry/domain/laundry_service.dart';
import '../../luggage/domain/luggage_service.dart';
import '../../maintenance/domain/maintenance_service.dart';
import '../../missions/data/mission_catalog.dart';
import '../../missions/domain/hotel_mission.dart';
import '../../missions/domain/hotel_mission_manager.dart';
import '../../progression/data/properties.dart';
import '../../progression/domain/hotel_progress.dart';
import '../../progression/domain/hotel_upgrade_manager.dart';
import '../../progression/domain/reward_manager.dart';
import '../../reception/domain/checkout_service.dart';
import '../../reception/domain/reception_service.dart';
import '../../restaurant/domain/restaurant_service.dart';
import '../../room_service/domain/room_service_manager.dart';
import '../../settings/domain/game_settings.dart';
import '../../staff/domain/staff_manager.dart';
import '../../tasks/domain/hotel_task_manager.dart';
import 'game_state.dart';
import 'hotel_state.dart';
import 'hotel_world_manager.dart';

class MissionCompletion {
  const MissionCompletion({
    required this.mission,
    required this.grant,
    this.unlockedFacilities = const [],
    this.unlockedProperties = const [],
    this.firstTime = true,
  });
  final HotelMission mission;
  final RewardGrant grant;
  final List<FacilityId> unlockedFacilities;
  final List<PropertyDef> unlockedProperties;
  final bool firstTime;
}

/// The whole game as a plain-Dart object: every player intent, committed
/// atomically with rewards, mission counting and unlocks. Used by the
/// Riverpod controller and directly by tests/bots.
class GameEngine {
  GameEngine(this.state);

  factory GameEngine.newGame({int seed = 1}) {
    const world = HotelWorldManager();
    final hotel = world.createProperty(properties.first, 0, seed: seed);
    return GameEngine(
      GameState(
        progress: const HotelProgress(),
        activePropertyId: hotel.propertyId,
        properties: {hotel.propertyId: hotel},
      ),
    );
  }

  GameState state;
  List<GameEvent> lastEvents = const [];
  Hint? lastHint;
  MissionCompletion? lastCompletion;
  RewardGrant lastGrant = const RewardGrant();

  static const reception = ReceptionService();
  static const checkout = CheckoutService();
  static const luggage = LuggageService();
  static const housekeeping = HousekeepingService();
  static const inspection = RoomInspectionService();
  static const roomService = RoomServiceManager();
  static const restaurant = RestaurantService();
  static const chores = FacilityChoreService();
  static const laundry = LaundryService();
  static const maintenance = MaintenanceService();
  static const staff = StaffManager();
  static const upgrades = HotelUpgradeManager();
  static const decoration = RoomDecorationService();
  static const missions = HotelMissionManager();
  static const rewards = RewardManager();
  static const world = HotelWorldManager();
  static const expansion = HotelExpansionManager();
  static const guests = GuestManager();
  static const tasks = HotelTaskManager();

  HotelState get hotel => state.hotel;
  HotelProgress get progress => state.progress;
  HotelMission? get activeMission => missionById(progress.activeMissionId);

  // ------------------------------------------------------------------ commit

  bool commit(ActionResult r, {bool countForMission = true}) {
    lastCompletion = null;
    lastGrant = const RewardGrant();
    if (!r.ok) {
      lastHint = r.hint;
      lastEvents = const [];
      return false;
    }
    lastHint = null;
    final events = <GameEvent>[...r.events];
    var gs = state.withHotel(r.state);
    var p = gs.progress;
    final grant = rewards.forEvents(events);
    p = rewards.apply(p, grant);
    var total = grant;

    final m = missionById(p.activeMissionId);
    if (m != null && countForMission) {
      p = p.copyWith(missionCounters: missions.count(p, m, events));
      if (missions.isComplete(p, m)) {
        final before = gs.hotel.facilities.entries
            .where((e) => e.value.unlocked)
            .map((e) => e.key)
            .toSet();
        final firstTime = !p.completedMissions.contains(m.missionId);
        p = p.copyWith(
          completedMissions: {...p.completedMissions, m.missionId},
          clearActive: true,
          missionCounters: const {},
        );
        var missionGrant = const RewardGrant();
        final paid = rewards.missionReward(p, m);
        if (paid != null) {
          missionGrant = paid.$1;
          p = paid.$2;
        }
        total = total + missionGrant;
        // New hotel locations.
        final newProps = expansion.newlyUnlocked(p);
        if (newProps.isNotEmpty) {
          p = p.copyWith(
            unlockedProperties: {
              ...p.unlockedProperties,
              ...newProps.map((e) => e.id),
            },
          );
          for (final d in newProps) {
            events.add(GameEvent(GameEventType.propertyUnlocked, tags: [d.id]));
          }
        }
        final synced = world.syncUnlocks(gs.hotel, p.missionsCompleted);
        gs = gs.withHotel(synced);
        final after = synced.facilities.entries
            .where((e) => e.value.unlocked)
            .map((e) => e.key)
            .toSet();
        events.add(
          GameEvent(GameEventType.missionCompleted, tags: [m.missionId]),
        );
        lastCompletion = MissionCompletion(
          mission: m,
          grant: missionGrant,
          unlockedFacilities: after.difference(before).toList(),
          unlockedProperties: newProps,
          firstTime: firstTime,
        );
      }
    }
    state = gs.copyWith(progress: p);
    lastGrant = total;
    lastEvents = List.unmodifiable(events);
    return true;
  }

  bool _run(ActionResult Function(HotelState s) f) => commit(f(hotel));

  bool _fail(Hint h) {
    lastHint = h;
    lastEvents = const [];
    lastCompletion = null;
    lastGrant = const RewardGrant();
    return false;
  }

  // --------------------------------------------------------------- reception
  bool greet(String guestId) => _run((s) => reception.greet(s, guestId));
  bool viewRooms() => _run(reception.viewRooms);
  bool assignRoom(String guestId, String roomId) =>
      _run((s) => reception.assignRoom(s, guestId, roomId));
  bool giveKey(String guestId, String roomId) =>
      _run((s) => reception.giveKey(s, guestId, roomId));
  bool guide(String guestId) => _run((s) => reception.guide(s, guestId));
  bool takeKeyBack(String guestId) =>
      _run((s) => reception.takeKeyBack(s, guestId));
  bool sayGoodbye(String guestId) =>
      _run((s) => checkout.sayGoodbye(s, guestId));

  // ----------------------------------------------------------------- luggage
  bool loadLuggage(String id) => _run((s) => luggage.load(s, id));
  bool unloadLuggage(String id) => _run((s) => luggage.unload(s, id));
  bool deliverLuggage(String roomId) => _run((s) => luggage.deliver(s, roomId));

  // ------------------------------------------------------------ housekeeping
  bool clean(String roomId, CleaningAction a) =>
      _run((s) => housekeeping.act(s, roomId, a));
  bool inspect(String roomId) => _run((s) => inspection.inspect(s, roomId));

  // ------------------------------------------------------------ room service
  bool loadItem(ItemType i) => _run((s) => roomService.loadItem(s, i));
  bool unloadItem(ItemType i) => _run((s) => roomService.unloadItem(s, i));
  bool deliverRoomService(String roomId) =>
      _run((s) => roomService.deliver(s, roomId));

  // -------------------------------------------------------------- restaurant
  bool startCooking(ItemType dish) =>
      _run((s) => restaurant.startCooking(s, dish));
  bool cookStep(ItemType choice) => _run((s) => restaurant.cookStep(s, choice));
  bool serve(int table, ItemType dish) =>
      _run((s) => restaurant.serve(s, table, dish));
  bool finishMeal(int table) => _run((s) => restaurant.finishMeal(s, table));
  bool clearTable(int table) => _run((s) => restaurant.clearTable(s, table));
  bool washDish() => _run(restaurant.washDish);
  bool refillBuffet(ItemType food) =>
      _run((s) => restaurant.refillBuffet(s, food));

  // -------------------------------------------------------------- facilities
  bool startChore(FacilityId f, String choreId) =>
      _run((s) => chores.start(s, f, choreId));
  bool applyChore(FacilityId f, int index, {ItemType? item}) =>
      _run((s) => chores.apply(s, f, index, item: item));

  // ----------------------------------------------------------------- laundry
  bool sortLaundry(ItemType item, ItemType basket) =>
      _run((s) => laundry.sort(s, item, basket));
  bool startWash() => _run(laundry.startWash);
  bool finishWash() => _run(laundry.finishWash);
  bool startDry() => _run(laundry.startDry);
  bool finishDry() => _run(laundry.finishDry);
  bool fold(ItemType item) => _run((s) => laundry.fold(s, item));
  bool shelve(ItemType item, ItemType shelf) =>
      _run((s) => laundry.shelve(s, item, shelf));

  // ------------------------------------------------------------- maintenance
  bool applyFix(String issueId, int index, {ItemType? item}) =>
      _run((s) => maintenance.apply(s, issueId, index, item: item));

  // ------------------------------------------------------------------- staff
  bool hire(String staffId) {
    final m = hotel.staff.where((x) => x.staffId == staffId).firstOrNull;
    if (m == null) return _fail(Hint.notFound);
    if (!staff.isUnlocked(m, progress.missionsCompleted)) {
      return _fail(Hint.notUnlocked);
    }
    if (m.hired) return _fail(Hint.alreadyDone);
    if (progress.coins < m.hireCost) return _fail(Hint.notEnoughCoins);
    final ok = _run((s) => staff.hire(s, staffId));
    if (ok) {
      state = state.copyWith(
        progress: progress.copyWith(coins: progress.coins - m.hireCost),
      );
    }
    return ok;
  }

  bool assignStaff(String staffId, Department? d) =>
      _run((s) => staff.assign(s, staffId, d));

  bool runShift() {
    if (!state.settings.staffAutomation) return false;
    final r = staff.runShift(hotel);
    if (!r.ok) return false;
    return commit(r);
  }

  // ---------------------------------------------------------------- upgrades
  bool buyUpgrade(UpgradeTarget t) {
    final reason = upgrades.canBuy(
      hotel,
      t,
      coins: progress.coins,
      stars: progress.stars,
    );
    if (reason != null) return _fail(reason);
    final cost = upgrades.nextCost(hotel, t);
    final ok = _run(
      (s) => upgrades.buy(s, t, coins: progress.coins, stars: progress.stars),
    );
    if (ok) {
      state = state.copyWith(
        progress: progress.copyWith(coins: progress.coins - cost),
      );
    }
    return ok;
  }

  // -------------------------------------------------------------- decoration
  bool placeDecor(String area, String itemId, double x, double y) => _run(
    (s) => decoration.place(s, area, itemId, x, y, stars: progress.stars),
  );
  bool moveDecor(String area, String uid, double x, double y) =>
      _run((s) => decoration.move(s, area, uid, x, y));
  bool recolorDecor(String area, String uid) =>
      _run((s) => decoration.recolor(s, area, uid));
  bool removeDecor(String area, String uid) =>
      _run((s) => decoration.remove(s, area, uid));

  // -------------------------------------------------------------- properties
  bool switchProperty(String id) {
    if (!expansion.isUnlocked(progress, id)) return _fail(Hint.notUnlocked);
    if (id == state.activePropertyId) return _fail(Hint.alreadyDone);
    final existing = state.properties[id];
    final h = existing != null
        ? world.syncUnlocks(existing, progress.missionsCompleted)
        : world.createProperty(propertyById(id), progress.missionsCompleted);
    state = state.withHotel(h).copyWith(activePropertyId: id);
    lastEvents = [
      GameEvent(GameEventType.propertySwitched, tags: [id]),
    ];
    lastHint = null;
    final active = progress.activeMissionId;
    if (active != null) startMission(active);
    return true;
  }

  // ---------------------------------------------------------------- missions
  bool startMission(String id) {
    final m = missionById(id);
    if (m == null) return _fail(Hint.notFound);
    if (!missions.isUnlocked(progress, m)) return _fail(Hint.notUnlocked);
    final synced = world.syncUnlocks(hotel, progress.missionsCompleted);
    final b = HotelBuilder(synced);
    for (final role in m.requiredStaff) {
      final member = b.staff.values.where((s) => s.role == role).firstOrNull;
      if (member != null && !member.hired) {
        b.staff[member.staffId] = member.copyWith(hired: true);
      }
    }
    missions.seed(b, m);
    b.emit(GameEventType.missionStarted, tags: [m.missionId]);
    state = state.copyWith(
      progress: progress.copyWith(
        activeMissionId: m.missionId,
        missionCounters: missions.initialCounters(m, synced),
      ),
    );
    final ok = commit(b.ok(), countForMission: false);
    // A mission whose objectives are already satisfied (e.g. upgrade maxed)
    // completes immediately.
    final p = state.progress;
    if (ok && missions.isComplete(p, m)) {
      commit(ActionResult(hotel, const []));
    }
    return ok;
  }

  void abandonMission() {
    state = state.copyWith(
      progress: progress.copyWith(clearActive: true, missionCounters: const {}),
    );
  }

  // -------------------------------------------------------------------- time

  /// Good night → good morning.
  bool goodNight() {
    final b = HotelBuilder(hotel);
    b.day++;
    final m = activeMission;
    final freeze =
        m != null && !m.objectives.any((o) => o.type == ObjectiveType.night)
        ? m.missionId
        : null;
    guests.advanceNight(b, frozenMissionId: freeze);
    if (b.facilities[FacilityId.restaurant]?.unlocked ?? false) {
      restaurant.morning(b);
    }
    maintenance.maybeRandomIssue(b);
    // A gently living hotel: someone new arrives if it's quiet.
    final staying = b.guests.values
        .where((g) => g.guestType != GuestType.visitor)
        .length;
    if (m == null && staying < 3) {
      guests.spawnArrival(b, _randomWalkIn(b));
    }
    b.emit(GameEventType.nightPassed, amount: 1);
    final ok = commit(b.ok());
    final completion = lastCompletion;
    final events = lastEvents;
    if (ok && state.settings.staffAutomation) {
      runShift();
      lastEvents = [...events, ...lastEvents];
      lastCompletion ??= completion;
    }
    return ok;
  }

  GuestSpawn _randomWalkIn(HotelBuilder b) {
    final types = [
      GuestType.single,
      GuestType.couple,
      GuestType.family,
      GuestType.single,
    ];
    final t = types[b.rng.nextInt(types.length)];
    final asks = roomServiceItems
        .where(
          (i) =>
              itemSource(i) != ItemSource.kitchen ||
              (b.facilities[FacilityId.restaurant]?.unlocked ?? false),
        )
        .toList();
    return GuestSpawn(
      type: t,
      nights: 1 + b.rng.nextInt(2),
      requests: b.rng.nextBool()
          ? [asks[b.rng.nextInt(asks.length)]]
          : const [],
    );
  }

  /// Free play: ring the bell at the door to invite a new guest.
  bool inviteGuest({String? characterId}) {
    if (hotel.arrivalsQueue.length >= 4) return _fail(Hint.trolleyFull);
    final b = HotelBuilder(hotel);
    final w = _randomWalkIn(b);
    guests.spawnArrival(
      b,
      characterId == null
          ? w
          : GuestSpawn(
              characterId: characterId,
              type: characterOf(characterId).child ? GuestType.family : w.type,
              nights: w.nights,
              requests: w.requests,
            ),
    );
    return commit(b.ok());
  }

  /// Free play: open the restaurant door for a hungry visitor.
  bool inviteDiner() {
    if (!hotel.facilityUnlocked(FacilityId.restaurant)) {
      return _fail(Hint.notUnlocked);
    }
    final b = HotelBuilder(hotel);
    final order = menu[b.rng.nextInt(menu.length)];
    if (restaurant.seatDiner(b, order) == null) return _fail(Hint.tableBusy);
    return commit(b.ok());
  }

  bool pauseDepartments(Set<Department> d) {
    final r = tasks.pauseDepartments(hotel, d);
    if (identical(r.state, hotel)) return false;
    state = state.withHotel(r.state);
    return true;
  }

  // ---------------------------------------------------------------- settings
  void updateSettings(GameSettings s) => state = state.copyWith(settings: s);

  void markTutorial(String key) {
    if (progress.tutorialsSeen.contains(key)) return;
    state = state.copyWith(
      progress: progress.copyWith(
        tutorialsSeen: {...progress.tutorialsSeen, key},
      ),
    );
  }

  void recordChallenge(String id, int seconds) {
    final best = progress.challengeBest[id];
    if (best != null && best <= seconds) return;
    state = state.copyWith(
      progress: progress.copyWith(
        challengeBest: {...progress.challengeBest, id: seconds},
      ),
    );
  }
}
