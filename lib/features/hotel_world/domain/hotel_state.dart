import 'dart:collection';
import 'dart:math';

import '../../../core/engine/enums.dart';
import '../../../core/engine/game_event.dart';
import '../../../core/utilities/json.dart';
import '../../decoration/domain/placed_decor.dart';
import '../../facilities/domain/facility_state.dart';
import '../../guests/domain/entities/guest.dart';
import '../../guests/domain/entities/reservation.dart';
import '../../laundry/domain/laundry_state.dart';
import '../../luggage/domain/luggage.dart';
import '../../maintenance/domain/maintenance_issue.dart';
import '../../restaurant/domain/restaurant_state.dart';
import '../../rooms/domain/entities/hotel_room.dart';
import '../../staff/domain/staff_member.dart';
import '../../tasks/domain/hotel_service_task.dart';

/// The complete, immutable state of one hotel property.
class HotelState {
  const HotelState({
    required this.propertyId,
    this.tick = 0,
    this.nextId = 1,
    this.seed = 1,
    this.day = 1,
    required this.rooms,
    this.guests = const [],
    this.reservations = const [],
    this.luggage = const [],
    this.tasks = const [],
    required this.staff,
    required this.facilities,
    required this.inventory,
    this.luggageTrolley = const [],
    this.serviceTrolley = const {},
    required this.restaurant,
    this.laundry = const LaundryState(),
    this.issues = const [],
    this.decor = const {},
    this.upgrades = const {},
  });

  final String propertyId;

  /// Logical clock, +1 per committed action (task start/completion times).
  final int tick;
  final int nextId;
  final int seed;
  final int day;
  final List<HotelRoom> rooms;
  final List<Guest> guests;
  final List<Reservation> reservations;
  final List<Luggage> luggage;
  final List<HotelServiceTask> tasks;
  final List<StaffMember> staff;
  final Map<FacilityId, FacilityState> facilities;
  final Map<ItemType, int> inventory;
  final List<String> luggageTrolley;
  final Map<ItemType, int> serviceTrolley;
  final RestaurantState restaurant;
  final LaundryState laundry;
  final List<MaintenanceIssue> issues;
  final Map<String, List<PlacedDecor>> decor;
  final Map<UpgradeTarget, int> upgrades;

  HotelRoom? room(String? id) {
    if (id == null) return null;
    for (final r in rooms) {
      if (r.roomId == id) return r;
    }
    return null;
  }

  Guest? guest(String? id) {
    if (id == null) return null;
    for (final g in guests) {
      if (g.guestId == id) return g;
    }
    return null;
  }

  Reservation? reservation(String? id) {
    if (id == null) return null;
    for (final r in reservations) {
      if (r.reservationId == id) return r;
    }
    return null;
  }

  Luggage? bag(String id) {
    for (final l in luggage) {
      if (l.luggageId == id) return l;
    }
    return null;
  }

  HotelServiceTask? task(String? id) {
    if (id == null) return null;
    for (final t in tasks) {
      if (t.taskId == id) return t;
    }
    return null;
  }

  MaintenanceIssue? issue(String? id) {
    if (id == null) return null;
    for (final i in issues) {
      if (i.issueId == id) return i;
    }
    return null;
  }

  bool facilityUnlocked(FacilityId f) => facilities[f]?.unlocked ?? false;
  int upgradeLevel(UpgradeTarget t) => upgrades[t] ?? 0;
  int stock(ItemType t) => inventory[t] ?? 0;

  Iterable<HotelServiceTask> get openTasks =>
      tasks.where((t) => t.status.isOpen);

  List<Guest> get arrivalsQueue => guests
      .where(
        (g) =>
            g.guestStatus == GuestStatus.waitingAtDesk ||
            g.guestStatus == GuestStatus.checkingIn ||
            g.guestStatus == GuestStatus.keyReceived,
      )
      .toList();

  List<Guest> get checkoutQueue => guests
      .where(
        (g) =>
            g.guestStatus == GuestStatus.waitingCheckout ||
            g.guestStatus == GuestStatus.checkingOut,
      )
      .toList();

  Map<String, dynamic> toJson() => {
    'propertyId': propertyId,
    'tick': tick,
    'nextId': nextId,
    'seed': seed,
    'day': day,
    'rooms': rooms.map((e) => e.toJson()).toList(),
    'guests': guests.map((e) => e.toJson()).toList(),
    'reservations': reservations.map((e) => e.toJson()).toList(),
    'luggage': luggage.map((e) => e.toJson()).toList(),
    'tasks': tasks.map((e) => e.toJson()).toList(),
    'staff': staff.map((e) => e.toJson()).toList(),
    'facilities': {
      for (final e in facilities.entries) e.key.name: e.value.toJson(),
    },
    'inventory': itemMapToJson(inventory),
    'luggageTrolley': luggageTrolley,
    'serviceTrolley': itemMapToJson(serviceTrolley),
    'restaurant': restaurant.toJson(),
    'laundry': laundry.toJson(),
    'issues': issues.map((e) => e.toJson()).toList(),
    'decor': {
      for (final e in decor.entries)
        e.key: e.value.map((d) => d.toJson()).toList(),
    },
    'upgrades': {for (final e in upgrades.entries) e.key.name: e.value},
  };

  factory HotelState.fromJson(Map<String, dynamic> j) {
    final fac = <FacilityId, FacilityState>{};
    mapOf(j['facilities']).forEach((k, v) {
      final id = enumByNameOrNull(FacilityId.values, k);
      if (id != null) fac[id] = FacilityState.fromJson(mapOf(v));
    });
    final decor = <String, List<PlacedDecor>>{};
    mapOf(j['decor']).forEach((k, v) {
      decor[k] = mapList(v).map(PlacedDecor.fromJson).toList();
    });
    final upgrades = <UpgradeTarget, int>{};
    mapOf(j['upgrades']).forEach((k, v) {
      final t = enumByNameOrNull(UpgradeTarget.values, k);
      if (t != null) upgrades[t] = intOf(v);
    });
    return HotelState(
      propertyId: j['propertyId'] as String,
      tick: intOf(j['tick']),
      nextId: intOf(j['nextId'], 1),
      seed: intOf(j['seed'], 1),
      day: intOf(j['day'], 1),
      rooms: mapList(j['rooms']).map(HotelRoom.fromJson).toList(),
      guests: mapList(j['guests']).map(Guest.fromJson).toList(),
      reservations: mapList(
        j['reservations'],
      ).map(Reservation.fromJson).toList(),
      luggage: mapList(j['luggage']).map(Luggage.fromJson).toList(),
      tasks: mapList(j['tasks']).map(HotelServiceTask.fromJson).toList(),
      staff: mapList(j['staff']).map(StaffMember.fromJson).toList(),
      facilities: fac,
      inventory: itemMapFromJson(j['inventory']),
      luggageTrolley: stringList(j['luggageTrolley']),
      serviceTrolley: itemMapFromJson(j['serviceTrolley']),
      restaurant: j['restaurant'] is Map
          ? RestaurantState.fromJson(mapOf(j['restaurant']))
          : RestaurantState.initial(),
      laundry: j['laundry'] is Map
          ? LaundryState.fromJson(mapOf(j['laundry']))
          : const LaundryState(),
      issues: mapList(j['issues']).map(MaintenanceIssue.fromJson).toList(),
      decor: decor,
      upgrades: upgrades,
    );
  }
}

/// Outcome of a domain action. A refused action carries a [hint] and the
/// unchanged state.
class ActionResult {
  const ActionResult(this.state, this.events, [this.hint]);
  const ActionResult.fail(this.state, Hint this.hint) : events = const [];

  final HotelState state;
  final List<GameEvent> events;
  final Hint? hint;

  bool get ok => hint == null;
}

/// Mutable working copy used *inside* a single service call, so that every
/// related change (room, guest, key, luggage, task) lands in one new state.
class HotelBuilder {
  HotelBuilder(this.base)
    : rooms = LinkedHashMap.fromEntries(
        base.rooms.map((r) => MapEntry(r.roomId, r)),
      ),
      guests = LinkedHashMap.fromEntries(
        base.guests.map((g) => MapEntry(g.guestId, g)),
      ),
      reservations = LinkedHashMap.fromEntries(
        base.reservations.map((r) => MapEntry(r.reservationId, r)),
      ),
      luggage = LinkedHashMap.fromEntries(
        base.luggage.map((l) => MapEntry(l.luggageId, l)),
      ),
      tasks = LinkedHashMap.fromEntries(
        base.tasks.map((t) => MapEntry(t.taskId, t)),
      ),
      staff = LinkedHashMap.fromEntries(
        base.staff.map((s) => MapEntry(s.staffId, s)),
      ),
      issues = LinkedHashMap.fromEntries(
        base.issues.map((i) => MapEntry(i.issueId, i)),
      ),
      facilities = Map.of(base.facilities),
      inventory = Map.of(base.inventory),
      luggageTrolley = List.of(base.luggageTrolley),
      serviceTrolley = Map.of(base.serviceTrolley),
      restaurant = base.restaurant,
      laundry = base.laundry,
      decor = {for (final e in base.decor.entries) e.key: List.of(e.value)},
      upgrades = Map.of(base.upgrades),
      nextId = base.nextId,
      tick = base.tick + 1,
      day = base.day;

  final HotelState base;
  final LinkedHashMap<String, HotelRoom> rooms;
  final LinkedHashMap<String, Guest> guests;
  final LinkedHashMap<String, Reservation> reservations;
  final LinkedHashMap<String, Luggage> luggage;
  final LinkedHashMap<String, HotelServiceTask> tasks;
  final LinkedHashMap<String, StaffMember> staff;
  final LinkedHashMap<String, MaintenanceIssue> issues;
  final Map<FacilityId, FacilityState> facilities;
  final Map<ItemType, int> inventory;
  final List<String> luggageTrolley;
  final Map<ItemType, int> serviceTrolley;
  RestaurantState restaurant;
  LaundryState laundry;
  final Map<String, List<PlacedDecor>> decor;
  final Map<UpgradeTarget, int> upgrades;
  int nextId;
  int tick;
  int day;
  final List<GameEvent> events = [];

  Random? _rng;
  Random get rng =>
      _rng ??= Random(base.seed * 7919 + base.nextId * 31 + base.tick);

  String newId(String prefix) => '$prefix${nextId++}';

  void emit(
    GameEventType type, {
    List<String> tags = const [],
    String? guestId,
    String? roomId,
    int amount = 1,
  }) => events.add(
    GameEvent(
      type,
      tags: tags,
      guestId: guestId,
      roomId: roomId,
      amount: amount,
    ),
  );

  int stock(ItemType t) => inventory[t] ?? 0;

  void addStock(ItemType t, int delta) {
    final v = stock(t) + delta;
    if (v <= 0) {
      inventory.remove(t);
    } else {
      inventory[t] = v;
    }
  }

  HotelState build() => HotelState(
    propertyId: base.propertyId,
    tick: tick,
    nextId: nextId,
    seed: base.seed,
    day: day,
    rooms: List.unmodifiable(rooms.values),
    guests: List.unmodifiable(
      guests.values.where((g) => g.guestStatus != GuestStatus.departed),
    ),
    reservations: List.unmodifiable(
      reservations.values.where(
        (r) =>
            guests[r.guestId]?.guestStatus != GuestStatus.departed &&
            guests.containsKey(r.guestId),
      ),
    ),
    luggage: List.unmodifiable(
      luggage.values.where(
        (l) =>
            guests[l.guestId] != null &&
            guests[l.guestId]!.guestStatus != GuestStatus.departed,
      ),
    ),
    tasks: List.unmodifiable(_prunedTasks()),
    staff: List.unmodifiable(staff.values),
    facilities: Map.unmodifiable(facilities),
    inventory: Map.unmodifiable(inventory),
    luggageTrolley: List.unmodifiable(
      luggageTrolley.where(
        (id) =>
            luggage[id] != null &&
            guests[luggage[id]!.guestId]?.guestStatus != GuestStatus.departed,
      ),
    ),
    serviceTrolley: Map.unmodifiable(serviceTrolley),
    restaurant: restaurant,
    laundry: laundry,
    issues: List.unmodifiable(issues.values.where((i) => !i.fixed)),
    decor: Map.unmodifiable(decor),
    upgrades: Map.unmodifiable(upgrades),
  );

  /// Keep every open task and the 30 most recently finished ones.
  Iterable<HotelServiceTask> _prunedTasks() {
    final open = tasks.values.where((t) => t.status.isOpen).toList();
    final done = tasks.values.where((t) => !t.status.isOpen).toList()
      ..sort(
        (a, b) => (b.completionTime ?? 0).compareTo(a.completionTime ?? 0),
      );
    return [...open, ...done.take(30)];
  }

  ActionResult ok() => ActionResult(build(), List.unmodifiable(events));
  ActionResult fail(Hint hint) => ActionResult.fail(base, hint);
}
