import '../../hotel_world/domain/hotel_state.dart';
import 'entities/reservation.dart';
import 'guest_manager.dart';

class ReservationManager {
  const ReservationManager();

  String create(
    HotelBuilder b,
    String guestId,
    GuestSpawn spec, {
    bool checkedIn = false,
  }) {
    final id = b.newId('res');
    b.reservations[id] = Reservation(
      reservationId: id,
      guestId: guestId,
      roomType: spec.preferredRoom,
      roomTypeRequired: spec.roomTypeRequired,
      guestCount: spec.party,
      nights: spec.nights,
      requestedServices: spec.requests,
      checkInStatus: checkedIn
          ? CheckInStatus.checkedIn
          : CheckInStatus.pending,
    );
    return id;
  }

  void markCheckedIn(HotelBuilder b, String? reservationId) {
    final r = b.reservations[reservationId];
    if (r == null) return;
    b.reservations[r.reservationId] = r.copyWith(
      checkInStatus: CheckInStatus.checkedIn,
    );
  }

  void markCheckedOut(HotelBuilder b, String? reservationId) {
    final r = b.reservations[reservationId];
    if (r == null) return;
    b.reservations[r.reservationId] = r.copyWith(
      checkOutStatus: CheckOutStatus.done,
    );
  }
}
