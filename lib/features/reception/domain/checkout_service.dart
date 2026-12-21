import '../../../core/engine/enums.dart';
import '../../guests/domain/reservation_manager.dart';
import '../../housekeeping/domain/housekeeping_service.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../../tasks/domain/hotel_task_manager.dart';

enum CheckoutFeedback {
  veryHappy,
  happy,
  enjoyedActivities,
  needsBetterRoomService,
}

String feedbackText(CheckoutFeedback f) => switch (f) {
  CheckoutFeedback.veryHappy => 'Best hotel ever! We are SO happy!',
  CheckoutFeedback.happy => 'Thank you! We had a lovely stay.',
  CheckoutFeedback.enjoyedActivities => 'We loved all the fun things to do!',
  CheckoutFeedback.needsBetterRoomService =>
    'Lovely stay! Maybe a little faster room service next time.',
};

class CheckoutService {
  const CheckoutService();

  static const _tasks = HotelTaskManager();
  static const _housekeeping = HousekeepingService();
  static const _reservations = ReservationManager();

  CheckoutFeedback feedbackFor(HotelState s, String guestId) {
    final g = s.guest(guestId)!;
    final pending = s.tasks.any(
      (t) =>
          t.guestId == guestId &&
          t.taskType == TaskType.roomService &&
          t.status.isOpen,
    );
    if (pending) return CheckoutFeedback.needsBetterRoomService;
    if (g.satisfaction >= 85) return CheckoutFeedback.veryHappy;
    if (g.visitedFacility) return CheckoutFeedback.enjoyedActivities;
    return CheckoutFeedback.happy;
  }

  static int coinsFor(int nights, int satisfaction, bool pendingRequests) =>
      10 + 5 * nights + satisfaction ~/ 10 - (pendingRequests ? 4 : 0);

  /// Checkout steps 4–8: belongings back, goodbye, room to housekeeping.
  ActionResult sayGoodbye(HotelState s, String guestId) {
    final b = HotelBuilder(s);
    final g = b.guests[guestId];
    if (g == null) return b.fail(Hint.notFound);
    if (g.guestStatus == GuestStatus.waitingCheckout) return b.fail(Hint.noKey);
    if (g.guestStatus != GuestStatus.checkingOut) {
      return b.fail(Hint.notReadyYet);
    }
    final feedback = feedbackFor(s, guestId);
    final pending = feedback == CheckoutFeedback.needsBetterRoomService;
    final coins = coinsFor(g.nightsTotal, g.satisfaction, pending);
    for (final lid in g.luggageIds) {
      final l = b.luggage[lid];
      if (l != null) {
        b.luggage[lid] = l.copyWith(deliveryState: DeliveryState.returned);
      }
    }
    b.luggageTrolley.removeWhere((id) => g.luggageIds.contains(id));
    final roomId = g.assignedRoomId!;
    final room = b.rooms[roomId]!;
    b.rooms[roomId] = room.copyWith(clearGuest: true, clearKey: true);
    _housekeeping.receiveRoom(b, roomId);
    _tasks.complete(
      b,
      _tasks.openTaskForB(b, type: TaskType.checkout, guestId: guestId)?.taskId,
    );
    _tasks.cancelForGuest(b, guestId);
    _reservations.markCheckedOut(b, g.reservationId);
    b.guests[guestId] = g.copyWith(
      guestStatus: GuestStatus.departed,
      clearRoom: true,
    );
    b.emit(
      GameEventType.checkedOut,
      guestId: guestId,
      roomId: roomId,
      amount: coins,
      tags: [
        feedback.name,
        g.guestType.name,
        if (g.satisfaction >= 70 && !pending) 'happy',
      ],
    );
    return b.ok();
  }
}
