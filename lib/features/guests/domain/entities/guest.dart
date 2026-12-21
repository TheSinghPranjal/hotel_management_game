import '../../../../core/engine/enums.dart';
import '../../../../core/utilities/json.dart';

/// A guest (or a whole family/party shown by its lead character).
class Guest {
  const Guest({
    required this.guestId,
    required this.characterId,
    required this.guestType,
    required this.partySize,
    this.reservationId,
    this.assignedRoomId,
    this.luggageIds = const [],
    required this.guestStatus,
    this.serviceRequests = const [],
    this.satisfaction = 70,
    this.nightsTotal = 1,
    this.nightsStayed = 0,
    this.greeted = false,
    this.guided = false,
    this.hasKey = false,
    this.visitedFacility = false,
    this.missionId,
    this.companions = const [],
  });

  final String guestId;
  final String characterId;
  final GuestType guestType;
  final int partySize;
  final String? reservationId;
  final String? assignedRoomId;
  final List<String> luggageIds;
  final GuestStatus guestStatus;
  final List<String> serviceRequests;
  final int satisfaction;
  final int nightsTotal;
  final int nightsStayed;
  final bool greeted;
  final bool guided;
  final bool hasKey;
  final bool visitedFacility;
  final String? missionId;

  /// Character ids of family/group members travelling with the lead guest.
  final List<String> companions;

  double get stayProgress => nightsTotal == 0
      ? 1
      : (nightsStayed / nightsTotal).clamp(0, 1).toDouble();

  bool get isStaying =>
      assignedRoomId != null &&
      guestStatus != GuestStatus.departed &&
      guestStatus != GuestStatus.visiting;

  Guest copyWith({
    String? reservationId,
    String? assignedRoomId,
    bool clearRoom = false,
    List<String>? luggageIds,
    GuestStatus? guestStatus,
    List<String>? serviceRequests,
    int? satisfaction,
    int? nightsTotal,
    int? nightsStayed,
    bool? greeted,
    bool? guided,
    bool? hasKey,
    bool? visitedFacility,
    String? missionId,
  }) => Guest(
    guestId: guestId,
    characterId: characterId,
    guestType: guestType,
    partySize: partySize,
    reservationId: reservationId ?? this.reservationId,
    assignedRoomId: clearRoom ? null : (assignedRoomId ?? this.assignedRoomId),
    luggageIds: luggageIds ?? this.luggageIds,
    guestStatus: guestStatus ?? this.guestStatus,
    serviceRequests: serviceRequests ?? this.serviceRequests,
    satisfaction: (satisfaction ?? this.satisfaction).clamp(0, 100),
    nightsTotal: nightsTotal ?? this.nightsTotal,
    nightsStayed: nightsStayed ?? this.nightsStayed,
    greeted: greeted ?? this.greeted,
    guided: guided ?? this.guided,
    hasKey: hasKey ?? this.hasKey,
    visitedFacility: visitedFacility ?? this.visitedFacility,
    missionId: missionId ?? this.missionId,
    companions: companions,
  );

  Map<String, dynamic> toJson() => {
    'guestId': guestId,
    'characterId': characterId,
    'guestType': guestType.name,
    'partySize': partySize,
    'reservationId': reservationId,
    'assignedRoomId': assignedRoomId,
    'luggageIds': luggageIds,
    'guestStatus': guestStatus.name,
    'serviceRequests': serviceRequests,
    'satisfaction': satisfaction,
    'nightsTotal': nightsTotal,
    'nightsStayed': nightsStayed,
    'greeted': greeted,
    'guided': guided,
    'hasKey': hasKey,
    'visitedFacility': visitedFacility,
    'missionId': missionId,
    'companions': companions,
  };

  factory Guest.fromJson(Map<String, dynamic> j) => Guest(
    guestId: j['guestId'] as String,
    characterId: j['characterId'] as String,
    guestType: enumByName(GuestType.values, j['guestType'], GuestType.single),
    partySize: intOf(j['partySize'], 1),
    reservationId: strOrNull(j['reservationId']),
    assignedRoomId: strOrNull(j['assignedRoomId']),
    luggageIds: stringList(j['luggageIds']),
    guestStatus: enumByName(
      GuestStatus.values,
      j['guestStatus'],
      GuestStatus.waitingAtDesk,
    ),
    serviceRequests: stringList(j['serviceRequests']),
    satisfaction: intOf(j['satisfaction'], 70),
    nightsTotal: intOf(j['nightsTotal'], 1),
    nightsStayed: intOf(j['nightsStayed']),
    greeted: boolOf(j['greeted']),
    guided: boolOf(j['guided']),
    hasKey: boolOf(j['hasKey']),
    visitedFacility: boolOf(j['visitedFacility']),
    missionId: strOrNull(j['missionId']),
    companions: stringList(j['companions']),
  );
}
