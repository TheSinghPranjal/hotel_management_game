import '../../../core/engine/enums.dart';
import 'hotel_state.dart';

/// Ownership rules that must always hold. Returns human-readable violations.
class HotelStateInvariants {
  const HotelStateInvariants();

  List<String> check(HotelState s) {
    final v = <String>[];
    final guestIds = s.guests.map((g) => g.guestId).toSet();
    for (final r in s.rooms) {
      if (r.assignedGuestId != null) {
        final g = s.guest(r.assignedGuestId);
        if (g == null) {
          v.add('${r.roomId} assigned to missing guest ${r.assignedGuestId}');
        } else if (g.assignedRoomId != r.roomId) {
          v.add(
            '${r.roomId} → ${g.guestId} but guest points at ${g.assignedRoomId}',
          );
        }
        if (r.roomState != RoomState.occupied &&
            r.roomState != RoomState.checkoutPending) {
          v.add('${r.roomId} has a guest but is ${r.roomState.name}');
        }
      } else if (r.roomState == RoomState.occupied) {
        v.add('${r.roomId} occupied without a guest');
      }
      if (r.keyHolderGuestId != null &&
          r.keyHolderGuestId != r.assignedGuestId) {
        v.add('${r.roomId} key held by non-occupant ${r.keyHolderGuestId}');
      }
    }
    final seenRooms = <String>{};
    for (final g in s.guests) {
      final roomId = g.assignedRoomId;
      if (roomId == null) continue;
      if (!seenRooms.add(roomId)) v.add('two guests in $roomId');
      final r = s.room(roomId);
      if (r == null || r.assignedGuestId != g.guestId) {
        v.add('${g.guestId} points at $roomId which is not theirs');
      }
      if (g.hasKey != (r?.keyHolderGuestId == g.guestId)) {
        v.add('${g.guestId} key flag disagrees with room $roomId');
      }
    }
    for (final l in s.luggage) {
      if (!guestIds.contains(l.guestId)) v.add('${l.luggageId} has no owner');
      final owner = s.guest(l.guestId);
      if (l.destinationRoomId != null &&
          owner?.assignedRoomId != null &&
          l.destinationRoomId != owner!.assignedRoomId) {
        v.add(
          '${l.luggageId} goes to ${l.destinationRoomId}, owner in ${owner.assignedRoomId}',
        );
      }
      final onTrolley = s.luggageTrolley.contains(l.luggageId);
      if (onTrolley != (l.deliveryState == DeliveryState.onTrolley)) {
        v.add('${l.luggageId} trolley flag mismatch');
      }
    }
    for (final t in s.tasks) {
      if (t.status == TaskStatus.completed && t.completionTime == null) {
        v.add('${t.taskId} completed without time');
      }
    }
    return v;
  }
}
