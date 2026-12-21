import '../../../core/engine/enums.dart';
import '../../../core/engine/items.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../../luggage/domain/luggage.dart';
import '../../room_service/domain/room_service_manager.dart';
import '../../rooms/domain/room_state_manager.dart';
import '../../tasks/domain/hotel_task_manager.dart';
import '../data/characters.dart';
import 'entities/guest.dart';
import 'entities/reservation.dart';
import 'reservation_manager.dart';

/// Description of a guest a mission (or the hotel itself) wants to create.
class GuestSpawn {
  const GuestSpawn({
    this.characterId,
    this.type = GuestType.single,
    this.partySize,
    this.roomType,
    this.roomTypeRequired = false,
    this.nights = 1,
    this.requests = const [],
    this.luggage,
  });

  final String? characterId;
  final GuestType type;
  final int? partySize;
  final RoomType? roomType;
  final bool roomTypeRequired;
  final int nights;
  final List<ItemType> requests;
  final List<LuggageKind>? luggage;

  int get party =>
      partySize ??
      switch (type) {
        GuestType.single || GuestType.visitor => 1,
        GuestType.couple || GuestType.group || GuestType.vip => 2,
        GuestType.family => 3,
      };

  List<LuggageKind> get bags =>
      luggage ??
      switch (type) {
        GuestType.family => const [
          LuggageKind.familyTrunk,
          LuggageKind.suitcase,
          LuggageKind.stroller,
        ],
        GuestType.couple ||
        GuestType.group => const [LuggageKind.suitcase, LuggageKind.bag],
        GuestType.vip => const [LuggageKind.suitcase, LuggageKind.surfboard],
        _ => const [LuggageKind.suitcase],
      };

  /// The room type the guest will be happiest in.
  RoomType? get preferredRoom =>
      roomType ??
      switch (type) {
        GuestType.family => RoomType.family,
        _ => null,
      };
}

/// `[towel, towel, soap]` → `{towel: 2, soap: 1}`: one request, several items.
Map<ItemType, int> requestCounts(List<ItemType> items) {
  final m = <ItemType, int>{};
  for (final i in items) {
    m[i] = (m[i] ?? 0) + 1;
  }
  return m;
}

class GuestManager {
  const GuestManager();

  static const _tasks = HotelTaskManager();
  static const _reservations = ReservationManager();
  static const _rooms = RoomStateManager();
  static const _roomService = RoomServiceManager();

  String _pickCharacter(HotelBuilder b) {
    final busy = b.guests.values
        .where((g) => g.guestStatus != GuestStatus.departed)
        .map((g) => g.characterId)
        .toSet();
    final free = mainGuests.where((c) => !busy.contains(c)).toList();
    final pool = free.isEmpty ? mainGuests : free;
    return pool[b.rng.nextInt(pool.length)];
  }

  List<String> _companions(String lead, int party) {
    final fam = families[lead] ?? const <String>[];
    return fam.take((party - 1).clamp(0, 3)).toList();
  }

  Guest _newGuest(
    HotelBuilder b,
    GuestSpawn spec,
    GuestStatus status, {
    String? missionId,
  }) {
    final id = b.newId('g');
    final character = spec.characterId ?? _pickCharacter(b);
    final g = Guest(
      guestId: id,
      characterId: character,
      guestType: spec.type,
      partySize: spec.party,
      guestStatus: status,
      nightsTotal: spec.nights,
      missionId: missionId,
      companions: _companions(character, spec.party),
    );
    b.guests[id] = g;
    return g;
  }

  List<String> _createLuggage(
    HotelBuilder b,
    String guestId,
    GuestSpawn spec, {
    String? roomId,
    DeliveryState state = DeliveryState.withGuest,
  }) {
    final ids = <String>[];
    for (final kind in spec.bags) {
      final lid = b.newId('l');
      b.luggage[lid] = Luggage(
        luggageId: lid,
        guestId: guestId,
        kind: kind,
        destinationRoomId: roomId,
        deliveryState: state,
      );
      ids.add(lid);
    }
    return ids;
  }

  /// A new guest walks into the lobby and waits at the reception desk.
  String spawnArrival(HotelBuilder b, GuestSpawn spec, {String? missionId}) {
    final g = _newGuest(
      b,
      spec,
      GuestStatus.waitingAtDesk,
      missionId: missionId,
    );
    final res = _reservations.create(b, g.guestId, spec);
    final bags = _createLuggage(b, g.guestId, spec);
    b.guests[g.guestId] = g.copyWith(reservationId: res, luggageIds: bags);
    _tasks.create(
      b,
      type: TaskType.checkIn,
      department: Department.reception,
      guestId: g.guestId,
    );
    b.emit(
      GameEventType.guestArrived,
      guestId: g.guestId,
      tags: [spec.type.name],
    );
    return g.guestId;
  }

  /// A guest who is already settled in [roomId] (used by mission seeds).
  String spawnStayer(
    HotelBuilder b,
    GuestSpawn spec,
    String roomId, {
    String? missionId,
  }) {
    final g = _newGuest(b, spec, GuestStatus.inRoom, missionId: missionId);
    final res = _reservations.create(b, g.guestId, spec, checkedIn: true);
    final bags = _createLuggage(
      b,
      g.guestId,
      spec,
      roomId: roomId,
      state: DeliveryState.delivered,
    );
    _rooms.transition(b, roomId, RoomState.occupied);
    b.rooms[roomId] = b.rooms[roomId]!.copyWith(
      assignedGuestId: g.guestId,
      keyHolderGuestId: g.guestId,
    );
    b.guests[g.guestId] = g.copyWith(
      reservationId: res,
      luggageIds: bags,
      assignedRoomId: roomId,
      hasKey: true,
      greeted: true,
      guided: true,
    );
    if (spec.requests.isNotEmpty) {
      _roomService.createRequest(b, g.guestId, requestCounts(spec.requests));
    }
    return g.guestId;
  }

  /// A guest whose stay is over and who is waiting at the desk to check out.
  String spawnDeparting(
    HotelBuilder b,
    GuestSpawn spec,
    String roomId, {
    String? missionId,
  }) {
    final id = spawnStayer(
      b,
      GuestSpawn(
        characterId: spec.characterId,
        type: spec.type,
        partySize: spec.partySize,
        roomType: spec.roomType,
        nights: spec.nights,
        luggage: spec.luggage,
      ),
      roomId,
      missionId: missionId,
    );
    final g = b.guests[id]!;
    b.guests[id] = g.copyWith(
      nightsStayed: g.nightsTotal,
      guestStatus: GuestStatus.waitingCheckout,
      satisfaction: 85,
    );
    final r = b.reservations[g.reservationId]!;
    b.reservations[r.reservationId] = r.copyWith(
      checkOutStatus: CheckOutStatus.due,
    );
    _tasks.create(
      b,
      type: TaskType.checkout,
      department: Department.reception,
      guestId: id,
      roomId: roomId,
    );
    return id;
  }

  /// A day visitor (restaurant / pool) who does not need a room.
  String spawnVisitor(HotelBuilder b, {String? characterId}) {
    final g = _newGuest(
      b,
      GuestSpawn(characterId: characterId, type: GuestType.visitor),
      GuestStatus.visiting,
    );
    return g.guestId;
  }

  void addSatisfaction(HotelBuilder b, String? guestId, int delta) {
    final g = b.guests[guestId];
    if (g == null) return;
    b.guests[g.guestId] = g.copyWith(satisfaction: g.satisfaction + delta);
  }

  /// Night passes: guests in rooms stay one more night. Guests whose stay is
  /// over come down to check out; the others may ask for something new.
  /// Guests spawned by [frozenMissionId] keep their stay going so the
  /// active mission can't be broken by tapping Good night.
  void advanceNight(HotelBuilder b, {String? frozenMissionId}) {
    for (final g in b.guests.values.toList()) {
      if (g.guestStatus != GuestStatus.inRoom) continue;
      if (frozenMissionId != null && g.missionId == frozenMissionId) continue;
      final stayed = g.nightsStayed + 1;
      if (stayed >= g.nightsTotal) {
        b.guests[g.guestId] = g.copyWith(
          nightsStayed: stayed,
          guestStatus: GuestStatus.waitingCheckout,
        );
        final r = b.reservations[g.reservationId];
        if (r != null) {
          b.reservations[r.reservationId] = r.copyWith(
            checkOutStatus: CheckOutStatus.due,
          );
        }
        _tasks.create(
          b,
          type: TaskType.checkout,
          department: Department.reception,
          guestId: g.guestId,
          roomId: g.assignedRoomId,
        );
      } else {
        b.guests[g.guestId] = g.copyWith(nightsStayed: stayed);
        final hasOpen = b.tasks.values.any(
          (t) =>
              t.guestId == g.guestId &&
              t.taskType == TaskType.roomService &&
              t.status.isOpen,
        );
        if (!hasOpen) {
          final choices = _requestChoices(b);
          final item = choices[b.rng.nextInt(choices.length)];
          _roomService.createRequest(b, g.guestId, {item: 1});
        }
      }
    }
  }

  List<ItemType> _requestChoices(HotelBuilder b) {
    final kitchenOpen = b.facilities[FacilityId.restaurant]?.unlocked ?? false;
    return roomServiceItems
        .where((i) => kitchenOpen || itemSource(i) != ItemSource.kitchen)
        .toList();
  }

  /// Gentle reset: a guest leaves early and happily; their room is tidied by
  /// the helper team so missions always have rooms to work with.
  void departGently(HotelBuilder b, String guestId) {
    final g = b.guests[guestId];
    if (g == null) return;
    final roomId = g.assignedRoomId;
    if (roomId != null && b.rooms[roomId] != null) {
      final room = b.rooms[roomId]!;
      if (room.assignedGuestId == guestId) {
        // occupied/checkoutPending → needsCleaning → inspection → ready:
        // the helper team tidies the room straight away.
        b.rooms[roomId] = room.copyWith(clearGuest: true, clearKey: true);
        _rooms.transition(b, roomId, RoomState.needsCleaning);
        _rooms.transition(b, roomId, RoomState.inspection);
        _rooms.transition(b, roomId, RoomState.ready);
        b.rooms[roomId] = b.rooms[roomId]!.copyWith(
          clearCleaning: true,
          cleanliness: 100,
          suppliesStocked: true,
        );
      }
    }
    b.luggageTrolley.removeWhere((id) => b.luggage[id]?.guestId == guestId);
    _tasks.cancelForGuest(b, guestId);
    for (final t in b.restaurant.tables) {
      if (t.guestId == guestId) {
        final tables = List.of(b.restaurant.tables);
        tables[t.index] = t.copyWith(clear: true);
        b.restaurant = b.restaurant.copyWith(tables: tables);
      }
    }
    b.guests[guestId] = g.copyWith(
      guestStatus: GuestStatus.departed,
      clearRoom: true,
      hasKey: false,
    );
  }
}
