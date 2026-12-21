import '../../../core/engine/enums.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../../room_service/domain/room_service_manager.dart';
import '../../tasks/domain/hotel_task_manager.dart';
import '../../guests/domain/guest_manager.dart';
import 'luggage.dart';

/// Bellhop service: suitcases → trolley → the owner's room.
class LuggageService {
  const LuggageService();

  static const int trolleyCapacity = 6;
  static const _tasks = HotelTaskManager();
  static const _roomService = RoomServiceManager();

  /// Bags waiting in the lobby whose owner already has a key.
  List<Luggage> waitingBags(HotelState s) => s.luggage
      .where(
        (l) =>
            l.deliveryState == DeliveryState.withGuest &&
            l.destinationRoomId != null &&
            (s.guest(l.guestId)?.hasKey ?? false),
      )
      .toList();

  ActionResult load(HotelState s, String luggageId) {
    final b = HotelBuilder(s);
    final l = b.luggage[luggageId];
    if (l == null) return b.fail(Hint.notFound);
    if (l.deliveryState != DeliveryState.withGuest) {
      return b.fail(Hint.alreadyDone);
    }
    final g = b.guests[l.guestId];
    if (g == null || !g.hasKey || l.destinationRoomId == null) {
      return b.fail(Hint.noKey);
    }
    if (b.luggageTrolley.length >= trolleyCapacity) {
      return b.fail(Hint.trolleyFull);
    }
    b.luggage[luggageId] = l.copyWith(deliveryState: DeliveryState.onTrolley);
    b.luggageTrolley.add(luggageId);
    final t = _tasks.openTaskForB(
      b,
      type: TaskType.luggage,
      guestId: l.guestId,
    );
    _tasks.start(b, t?.taskId);
    final onTrolley = g.luggageIds
        .where((id) => b.luggage[id]?.deliveryState != DeliveryState.withGuest)
        .length;
    if (onTrolley == g.luggageIds.length) {
      _tasks.markReady(b, t?.taskId);
    } else {
      _tasks.progress(b, t?.taskId, onTrolley / g.luggageIds.length / 2);
    }
    b.emit(
      GameEventType.luggageLoaded,
      guestId: l.guestId,
      tags: [l.kind.name],
    );
    return b.ok();
  }

  ActionResult unload(HotelState s, String luggageId) {
    final b = HotelBuilder(s);
    final l = b.luggage[luggageId];
    if (l == null || l.deliveryState != DeliveryState.onTrolley) {
      return b.fail(Hint.notFound);
    }
    b.luggage[luggageId] = l.copyWith(deliveryState: DeliveryState.withGuest);
    b.luggageTrolley.remove(luggageId);
    return b.ok();
  }

  /// Delivers every trolley bag that belongs in [roomId].
  ActionResult deliver(HotelState s, String roomId) {
    final b = HotelBuilder(s);
    if (b.rooms[roomId] == null) return b.fail(Hint.notFound);
    if (b.luggageTrolley.isEmpty) return b.fail(Hint.trolleyEmpty);
    final matching = b.luggageTrolley
        .where((id) => b.luggage[id]?.destinationRoomId == roomId)
        .toList();
    if (matching.isEmpty) return b.fail(Hint.wrongRoom);
    final owners = <String>{};
    for (final id in matching) {
      final l = b.luggage[id]!;
      // Ownership check: the room must still belong to the bag's owner.
      if (b.rooms[roomId]!.assignedGuestId != l.guestId) {
        return b.fail(Hint.wrongRoom);
      }
      b.luggage[id] = l.copyWith(deliveryState: DeliveryState.delivered);
      b.luggageTrolley.remove(id);
      owners.add(l.guestId);
      b.emit(
        GameEventType.luggageDelivered,
        guestId: l.guestId,
        roomId: roomId,
        tags: [l.kind.name],
      );
    }
    for (final gid in owners) {
      _maybeSettle(b, gid);
    }
    return b.ok();
  }

  /// When all of a guest's bags are in the room, they settle in and may ask
  /// for the services listed in their reservation.
  void _maybeSettle(HotelBuilder b, String guestId) {
    final g = b.guests[guestId];
    if (g == null) return;
    final all = g.luggageIds.every(
      (id) => b.luggage[id]?.deliveryState == DeliveryState.delivered,
    );
    final t = _tasks.openTaskForB(b, type: TaskType.luggage, guestId: guestId);
    if (!all) {
      final done = g.luggageIds
          .where(
            (id) => b.luggage[id]?.deliveryState == DeliveryState.delivered,
          )
          .length;
      _tasks.progress(b, t?.taskId, .5 + done / g.luggageIds.length / 2);
      return;
    }
    _tasks.complete(b, t?.taskId);
    if (g.guestStatus == GuestStatus.keyReceived ||
        g.guestStatus == GuestStatus.goingToRoom) {
      b.guests[guestId] = g.copyWith(
        guestStatus: GuestStatus.inRoom,
        satisfaction: g.satisfaction + 5,
      );
      final res = b.reservations[g.reservationId];
      if (res != null && res.requestedServices.isNotEmpty) {
        _roomService.createRequest(
          b,
          guestId,
          requestCounts(res.requestedServices),
        );
      }
    }
  }

  /// Bellhop staff: load and deliver everything waiting.
  ActionResult deliverAll(HotelState s) {
    var st = s;
    final events = <dynamic>[];
    for (final l in waitingBags(st)) {
      final r = load(st, l.luggageId);
      if (!r.ok) break;
      st = r.state;
      events.addAll(r.events);
    }
    final rooms = st.luggageTrolley
        .map((id) => st.bag(id)?.destinationRoomId)
        .whereType<String>()
        .toSet();
    for (final roomId in rooms) {
      final r = deliver(st, roomId);
      if (r.ok) {
        st = r.state;
        events.addAll(r.events);
      }
    }
    if (identical(st, s)) return ActionResult.fail(s, Hint.nothingToDo);
    return ActionResult(st, List.unmodifiable(events.cast()));
  }
}
