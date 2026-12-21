import '../../../core/engine/enums.dart';
import '../../../core/engine/game_event.dart';
import '../../guests/domain/reservation_manager.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../../rooms/domain/room_state_manager.dart';
import '../../tasks/domain/hotel_task_manager.dart';
import 'room_assignment_service.dart';

/// Front desk: welcome → booking card → room → key → guide; and the key
/// return that starts a checkout.
class ReceptionService {
  const ReceptionService();

  static const _assign = RoomAssignmentService();
  static const _tasks = HotelTaskManager();
  static const _reservations = ReservationManager();
  static const _rooms = RoomStateManager();

  ActionResult greet(HotelState s, String guestId) {
    final b = HotelBuilder(s);
    final g = b.guests[guestId];
    if (g == null) return b.fail(Hint.notFound);
    if (g.greeted) return b.fail(Hint.alreadyDone);
    if (g.guestStatus != GuestStatus.waitingAtDesk) {
      return b.fail(Hint.alreadyDone);
    }
    b.guests[guestId] = g.copyWith(
      greeted: true,
      guestStatus: GuestStatus.checkingIn,
      satisfaction: g.satisfaction + 5,
    );
    _tasks.start(
      b,
      _tasks.openTaskForB(b, type: TaskType.checkIn, guestId: guestId)?.taskId,
    );
    b.emit(GameEventType.greeted, guestId: guestId, tags: [g.guestType.name]);
    return b.ok();
  }

  /// Opening the room board is itself a learning step in mission 2.
  ActionResult viewRooms(HotelState s) {
    final b = HotelBuilder(s);
    b.emit(GameEventType.viewRooms);
    return b.ok();
  }

  ActionResult assignRoom(HotelState s, String guestId, String roomId) {
    final b = HotelBuilder(s);
    final g = b.guests[guestId];
    if (g == null) return b.fail(Hint.notFound);
    if (!g.greeted) {
      // Forgiving: assigning also counts as saying hello.
      b.guests[guestId] = g.copyWith(
        greeted: true,
        satisfaction: g.satisfaction + 5,
      );
    }
    final reason = _assign.assign(b, guestId, roomId);
    if (reason != null) return b.fail(reason);
    final room = b.rooms[roomId]!;
    final task = _tasks.openTaskForB(
      b,
      type: TaskType.checkIn,
      guestId: guestId,
    );
    _tasks.start(b, task?.taskId);
    _tasks.progress(b, task?.taskId, .6);
    b.emit(
      GameEventType.roomAssigned,
      guestId: guestId,
      roomId: roomId,
      tags: [room.roomType.name, g.guestType.name],
    );
    return b.ok();
  }

  /// The key for [roomId] is handed to [guestId].
  ActionResult giveKey(HotelState s, String guestId, String roomId) {
    final b = HotelBuilder(s);
    final g = b.guests[guestId];
    final room = b.rooms[roomId];
    if (g == null || room == null) return b.fail(Hint.notFound);
    if (g.assignedRoomId == null) return b.fail(Hint.noRoomAssigned);
    if (room.assignedGuestId != guestId) return b.fail(Hint.wrongGuest);
    if (g.hasKey || room.keyHolderGuestId != null) {
      return b.fail(Hint.alreadyDone);
    }
    b.rooms[roomId] = room.copyWith(keyHolderGuestId: guestId);
    b.guests[guestId] = g.copyWith(
      hasKey: true,
      guestStatus: GuestStatus.keyReceived,
      satisfaction: g.satisfaction + 5,
    );
    _reservations.markCheckedIn(b, g.reservationId);
    _tasks.complete(
      b,
      _tasks.openTaskForB(b, type: TaskType.checkIn, guestId: guestId)?.taskId,
    );
    _tasks.create(
      b,
      type: TaskType.luggage,
      department: Department.bellhop,
      guestId: guestId,
      roomId: roomId,
    );
    b.emit(GameEventType.keyGiven, guestId: guestId, roomId: roomId);
    b.emit(
      GameEventType.checkedIn,
      guestId: guestId,
      roomId: roomId,
      tags: [g.guestType.name, room.roomType.name],
    );
    return b.ok();
  }

  /// Show the guest the way to the elevator.
  ActionResult guide(HotelState s, String guestId) {
    final b = HotelBuilder(s);
    final g = b.guests[guestId];
    if (g == null) return b.fail(Hint.notFound);
    if (!g.hasKey) return b.fail(Hint.noKey);
    if (g.guided) return b.fail(Hint.alreadyDone);
    b.guests[guestId] = g.copyWith(
      guided: true,
      guestStatus: g.guestStatus == GuestStatus.keyReceived
          ? GuestStatus.goingToRoom
          : g.guestStatus,
    );
    b.emit(GameEventType.guided, guestId: guestId, roomId: g.assignedRoomId);
    return b.ok();
  }

  /// Checkout step 1–3: the guest gives the key back.
  ActionResult takeKeyBack(HotelState s, String guestId) {
    final b = HotelBuilder(s);
    final g = b.guests[guestId];
    if (g == null) return b.fail(Hint.notFound);
    if (g.guestStatus == GuestStatus.checkingOut) {
      return b.fail(Hint.alreadyDone);
    }
    if (g.guestStatus != GuestStatus.waitingCheckout) {
      return b.fail(Hint.notReadyYet);
    }
    final roomId = g.assignedRoomId;
    final room = b.rooms[roomId];
    if (room == null || room.keyHolderGuestId != guestId) {
      return b.fail(Hint.noKey);
    }
    b.rooms[room.roomId] = room.copyWith(clearKey: true);
    _rooms.transition(b, room.roomId, RoomState.checkoutPending);
    b.guests[guestId] = g.copyWith(
      hasKey: false,
      guestStatus: GuestStatus.checkingOut,
    );
    _tasks.start(
      b,
      _tasks.openTaskForB(b, type: TaskType.checkout, guestId: guestId)?.taskId,
    );
    b.emit(GameEventType.keyReturned, guestId: guestId, roomId: room.roomId);
    return b.ok();
  }

  /// Used by the receptionist staff member: the whole check-in in one go.
  ActionResult quickCheckIn(HotelState s, String guestId) {
    var st = s;
    final events = <GameEvent>[];
    final g = st.guest(guestId);
    if (g == null) return ActionResult.fail(s, Hint.notFound);
    final room = _assign.suggestedRoom(st, guestId);
    if (room == null) return ActionResult.fail(s, Hint.roomNotReady);
    for (final step in [
      if (!g.greeted) (HotelState x) => greet(x, guestId),
      (HotelState x) => assignRoom(x, guestId, room.roomId),
      (HotelState x) => giveKey(x, guestId, room.roomId),
    ]) {
      final r = step(st);
      if (!r.ok) return ActionResult.fail(s, r.hint!);
      st = r.state;
      events.addAll(r.events);
    }
    return ActionResult(st, List.unmodifiable(events));
  }
}
