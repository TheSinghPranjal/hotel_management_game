import '../../../core/engine/enums.dart';
import '../../../core/utilities/json.dart';

class Luggage {
  const Luggage({
    required this.luggageId,
    required this.guestId,
    required this.kind,
    this.destinationRoomId,
    this.deliveryState = DeliveryState.withGuest,
  });

  final String luggageId;

  /// Owner. Never changes.
  final String guestId;
  final LuggageKind kind;
  final String? destinationRoomId;
  final DeliveryState deliveryState;

  Luggage copyWith({String? destinationRoomId, DeliveryState? deliveryState}) =>
      Luggage(
        luggageId: luggageId,
        guestId: guestId,
        kind: kind,
        destinationRoomId: destinationRoomId ?? this.destinationRoomId,
        deliveryState: deliveryState ?? this.deliveryState,
      );

  Map<String, dynamic> toJson() => {
    'luggageId': luggageId,
    'guestId': guestId,
    'kind': kind.name,
    'destinationRoomId': destinationRoomId,
    'deliveryState': deliveryState.name,
  };

  factory Luggage.fromJson(Map<String, dynamic> j) => Luggage(
    luggageId: j['luggageId'] as String,
    guestId: j['guestId'] as String,
    kind: enumByName(LuggageKind.values, j['kind'], LuggageKind.suitcase),
    destinationRoomId: strOrNull(j['destinationRoomId']),
    deliveryState: enumByName(
      DeliveryState.values,
      j['deliveryState'],
      DeliveryState.withGuest,
    ),
  );
}
