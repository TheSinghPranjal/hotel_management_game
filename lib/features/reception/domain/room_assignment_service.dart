import '../../../core/engine/enums.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../../rooms/domain/entities/hotel_room.dart';
import '../../rooms/domain/room_state_manager.dart';

/// Binds a guest to a room. Guest, room and luggage are updated together so
/// ownership can never disagree.
class RoomAssignmentService {
  const RoomAssignmentService();

  static const validator = RoomAvailabilityValidator();
  static const _rooms = RoomStateManager();

  /// Returns null on success or the reason the room can't be used.
  Hint? assign(HotelBuilder b, String guestId, String roomId) {
    final g = b.guests[guestId];
    final room = b.rooms[roomId];
    if (g == null || room == null) return Hint.notFound;
    if (g.assignedRoomId != null) {
      return g.assignedRoomId == roomId
          ? Hint.alreadyDone
          : Hint.alreadyCheckedIn;
    }
    final res = b.reservations[g.reservationId];
    if (res == null) return Hint.notFound;
    final reason = validator.canAssign(room, res);
    if (reason != null) return reason;
    _rooms.transition(b, roomId, RoomState.occupied);
    b.rooms[roomId] = b.rooms[roomId]!.copyWith(assignedGuestId: guestId);
    b.guests[guestId] = g.copyWith(
      assignedRoomId: roomId,
      guestStatus: GuestStatus.checkingIn,
    );
    for (final lid in g.luggageIds) {
      final l = b.luggage[lid];
      if (l != null) b.luggage[lid] = l.copyWith(destinationRoomId: roomId);
    }
    return null;
  }

  List<HotelRoom> compatibleRooms(HotelState s, String guestId) {
    final g = s.guest(guestId);
    final res = s.reservation(g?.reservationId);
    if (res == null) return const [];
    return validator.compatibleRooms(s.rooms, res);
  }

  HotelRoom? suggestedRoom(HotelState s, String guestId) {
    final g = s.guest(guestId);
    final res = s.reservation(g?.reservationId);
    if (res == null) return null;
    return validator.bestRoom(s.rooms, res);
  }
}
