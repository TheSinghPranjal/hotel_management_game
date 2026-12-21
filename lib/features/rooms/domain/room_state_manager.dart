import '../../../core/engine/enums.dart';
import '../../guests/domain/entities/reservation.dart';
import '../../hotel_world/domain/hotel_state.dart';
import 'entities/hotel_room.dart';

class IllegalRoomTransition implements Exception {
  IllegalRoomTransition(this.from, this.to, this.roomId);
  final RoomState from;
  final RoomState to;
  final String roomId;
  @override
  String toString() =>
      'IllegalRoomTransition($roomId: ${from.name} → ${to.name})';
}

/// The only code allowed to change a room's [RoomState].
class RoomStateManager {
  const RoomStateManager();

  static const Map<RoomState, Set<RoomState>> legal = {
    RoomState.locked: {RoomState.available, RoomState.ready},
    RoomState.available: {
      RoomState.ready,
      RoomState.maintenance,
      RoomState.locked,
    },
    RoomState.ready: {
      RoomState.occupied,
      RoomState.maintenance,
      RoomState.locked,
    },
    RoomState.occupied: {RoomState.checkoutPending, RoomState.needsCleaning},
    RoomState.checkoutPending: {RoomState.needsCleaning},
    RoomState.needsCleaning: {RoomState.cleaning, RoomState.inspection},
    RoomState.cleaning: {RoomState.inspection},
    RoomState.inspection: {RoomState.ready},
    RoomState.maintenance: {RoomState.available},
  };

  static bool canTransition(RoomState from, RoomState to) =>
      from == to || (legal[from]?.contains(to) ?? false);

  HotelRoom transition(HotelBuilder b, String roomId, RoomState to) {
    final r = b.rooms[roomId]!;
    if (r.roomState == to) return r;
    if (!canTransition(r.roomState, to)) {
      throw IllegalRoomTransition(r.roomState, to, roomId);
    }
    final next = r.copyWith(roomState: to);
    b.rooms[roomId] = next;
    return next;
  }
}

/// Rules for which room may be given to which reservation. Never in widgets.
class RoomAvailabilityValidator {
  const RoomAvailabilityValidator();

  /// Returns `null` when the room can be assigned, otherwise the reason.
  Hint? canAssign(HotelRoom room, Reservation reservation) {
    if (room.assignedGuestId != null || room.roomState == RoomState.occupied) {
      return Hint.occupied;
    }
    if (room.roomState != RoomState.ready) return Hint.roomNotReady;
    if (reservation.roomTypeRequired &&
        reservation.roomType != null &&
        room.roomType != reservation.roomType) {
      return Hint.wrongRoomType;
    }
    if (room.capacity < reservation.guestCount) return Hint.roomTooSmall;
    return null;
  }

  List<HotelRoom> compatibleRooms(Iterable<HotelRoom> rooms, Reservation r) =>
      rooms.where((room) => canAssign(room, r) == null).toList();

  /// Best match: requested type first, then the smallest room that fits.
  HotelRoom? bestRoom(Iterable<HotelRoom> rooms, Reservation r) {
    final ok = compatibleRooms(rooms, r);
    if (ok.isEmpty) return null;
    ok.sort((a, b) {
      final at = a.roomType == r.roomType ? 0 : 1;
      final bt = b.roomType == r.roomType ? 0 : 1;
      if (at != bt) return at - bt;
      final c = a.capacity.compareTo(b.capacity);
      return c != 0 ? c : a.roomNumber.compareTo(b.roomNumber);
    });
    return ok.first;
  }
}
