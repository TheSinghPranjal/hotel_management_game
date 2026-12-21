import '../../../../core/engine/enums.dart';
import '../../../../core/utilities/json.dart';

enum CheckInStatus { pending, checkedIn }

enum CheckOutStatus { notDue, due, done }

class Reservation {
  const Reservation({
    required this.reservationId,
    required this.guestId,
    this.roomType,
    this.roomTypeRequired = false,
    required this.guestCount,
    required this.nights,
    this.requestedServices = const [],
    this.specialRequest,
    this.checkInStatus = CheckInStatus.pending,
    this.checkOutStatus = CheckOutStatus.notDue,
  });

  final String reservationId;
  final String guestId;

  /// Requested room type; `null` means "any room that fits".
  final RoomType? roomType;
  final bool roomTypeRequired;
  final int guestCount;
  final int nights;

  /// Room-service items the guest will ask for once settled in.
  final List<ItemType> requestedServices;
  final String? specialRequest;
  final CheckInStatus checkInStatus;
  final CheckOutStatus checkOutStatus;

  Reservation copyWith({
    CheckInStatus? checkInStatus,
    CheckOutStatus? checkOutStatus,
    List<ItemType>? requestedServices,
  }) => Reservation(
    reservationId: reservationId,
    guestId: guestId,
    roomType: roomType,
    roomTypeRequired: roomTypeRequired,
    guestCount: guestCount,
    nights: nights,
    requestedServices: requestedServices ?? this.requestedServices,
    specialRequest: specialRequest,
    checkInStatus: checkInStatus ?? this.checkInStatus,
    checkOutStatus: checkOutStatus ?? this.checkOutStatus,
  );

  Map<String, dynamic> toJson() => {
    'reservationId': reservationId,
    'guestId': guestId,
    'roomType': roomType?.name,
    'roomTypeRequired': roomTypeRequired,
    'guestCount': guestCount,
    'nights': nights,
    'requestedServices': requestedServices.map((e) => e.name).toList(),
    'specialRequest': specialRequest,
    'checkInStatus': checkInStatus.name,
    'checkOutStatus': checkOutStatus.name,
  };

  factory Reservation.fromJson(Map<String, dynamic> j) => Reservation(
    reservationId: j['reservationId'] as String,
    guestId: j['guestId'] as String,
    roomType: enumByNameOrNull(RoomType.values, j['roomType']),
    roomTypeRequired: boolOf(j['roomTypeRequired']),
    guestCount: intOf(j['guestCount'], 1),
    nights: intOf(j['nights'], 1),
    requestedServices: stringList(j['requestedServices'])
        .map((e) => enumByNameOrNull(ItemType.values, e))
        .whereType<ItemType>()
        .toList(),
    specialRequest: strOrNull(j['specialRequest']),
    checkInStatus: enumByName(
      CheckInStatus.values,
      j['checkInStatus'],
      CheckInStatus.pending,
    ),
    checkOutStatus: enumByName(
      CheckOutStatus.values,
      j['checkOutStatus'],
      CheckOutStatus.notDue,
    ),
  );
}
