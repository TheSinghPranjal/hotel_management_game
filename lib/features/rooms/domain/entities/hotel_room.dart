import '../../../../core/engine/enums.dart';
import '../../../../core/utilities/json.dart';

/// What still has to be done to turn a messy room into a sparkling one.
class CleaningChecklist {
  const CleaningChecklist({
    required this.rubbishLeft,
    required this.rubbishKinds,
    this.usedTowelsLeft = 2,
    this.blanketPulled = false,
    this.pillowsPlaced = 0,
    required this.dustLeft,
    this.bathroomLeft = 2,
    this.towelsHung = false,
    this.soapRefilled = false,
    this.toiletPaperPlaced = false,
    this.giftPlaced = false,
  });

  /// Number of rubbish pieces still on the floor.
  final int rubbishLeft;

  /// Visual variety for each original rubbish slot (0..3), drawn by the painter.
  final List<int> rubbishKinds;
  final int usedTowelsLeft;
  final bool blanketPulled;
  final int pillowsPlaced;
  final int dustLeft;
  final int bathroomLeft;
  final bool towelsHung;
  final bool soapRefilled;
  final bool toiletPaperPlaced;
  final bool giftPlaced;

  bool get bedMade => blanketPulled && pillowsPlaced >= 2;
  bool get toiletriesDone => soapRefilled && toiletPaperPlaced;

  /// Mandatory steps (the welcome gift is optional).
  bool get complete =>
      rubbishLeft == 0 &&
      usedTowelsLeft == 0 &&
      bedMade &&
      dustLeft == 0 &&
      bathroomLeft == 0 &&
      towelsHung &&
      toiletriesDone;

  int get totalSteps => 7;
  int get doneSteps => [
    rubbishLeft == 0,
    usedTowelsLeft == 0,
    bedMade,
    dustLeft == 0,
    bathroomLeft == 0,
    towelsHung,
    toiletriesDone,
  ].where((e) => e).length;

  CleaningChecklist copyWith({
    int? rubbishLeft,
    int? usedTowelsLeft,
    bool? blanketPulled,
    int? pillowsPlaced,
    int? dustLeft,
    int? bathroomLeft,
    bool? towelsHung,
    bool? soapRefilled,
    bool? toiletPaperPlaced,
    bool? giftPlaced,
  }) => CleaningChecklist(
    rubbishLeft: rubbishLeft ?? this.rubbishLeft,
    rubbishKinds: rubbishKinds,
    usedTowelsLeft: usedTowelsLeft ?? this.usedTowelsLeft,
    blanketPulled: blanketPulled ?? this.blanketPulled,
    pillowsPlaced: pillowsPlaced ?? this.pillowsPlaced,
    dustLeft: dustLeft ?? this.dustLeft,
    bathroomLeft: bathroomLeft ?? this.bathroomLeft,
    towelsHung: towelsHung ?? this.towelsHung,
    soapRefilled: soapRefilled ?? this.soapRefilled,
    toiletPaperPlaced: toiletPaperPlaced ?? this.toiletPaperPlaced,
    giftPlaced: giftPlaced ?? this.giftPlaced,
  );

  Map<String, dynamic> toJson() => {
    'rubbishLeft': rubbishLeft,
    'rubbishKinds': rubbishKinds,
    'usedTowelsLeft': usedTowelsLeft,
    'blanketPulled': blanketPulled,
    'pillowsPlaced': pillowsPlaced,
    'dustLeft': dustLeft,
    'bathroomLeft': bathroomLeft,
    'towelsHung': towelsHung,
    'soapRefilled': soapRefilled,
    'toiletPaperPlaced': toiletPaperPlaced,
    'giftPlaced': giftPlaced,
  };

  factory CleaningChecklist.fromJson(Map<String, dynamic> j) =>
      CleaningChecklist(
        rubbishLeft: intOf(j['rubbishLeft']),
        rubbishKinds: (j['rubbishKinds'] is List)
            ? (j['rubbishKinds'] as List)
                  .whereType<num>()
                  .map((e) => e.toInt())
                  .toList()
            : const [0, 1, 2],
        usedTowelsLeft: intOf(j['usedTowelsLeft']),
        blanketPulled: boolOf(j['blanketPulled']),
        pillowsPlaced: intOf(j['pillowsPlaced']),
        dustLeft: intOf(j['dustLeft']),
        bathroomLeft: intOf(j['bathroomLeft']),
        towelsHung: boolOf(j['towelsHung']),
        soapRefilled: boolOf(j['soapRefilled']),
        toiletPaperPlaced: boolOf(j['toiletPaperPlaced']),
        giftPlaced: boolOf(j['giftPlaced']),
      );
}

class HotelRoom {
  const HotelRoom({
    required this.roomId,
    required this.roomNumber,
    required this.roomType,
    required this.floorNumber,
    required this.roomState,
    this.cleanliness = 100,
    this.maintenanceIssueId,
    this.assignedGuestId,
    this.keyHolderGuestId,
    this.cleaning,
    this.suppliesStocked = true,
    this.welcomeGift = false,
  });

  final String roomId;
  final int roomNumber;
  final RoomType roomType;
  final int floorNumber;
  final RoomState roomState;
  final int cleanliness;
  final String? maintenanceIssueId;
  final String? assignedGuestId;

  /// Guest currently holding this room's (single) key; null = on the rack.
  final String? keyHolderGuestId;
  final CleaningChecklist? cleaning;
  final bool suppliesStocked;
  final bool welcomeGift;

  int get capacity => roomType.capacity;
  bool get isVacant => assignedGuestId == null;

  HotelRoom copyWith({
    RoomState? roomState,
    int? cleanliness,
    String? maintenanceIssueId,
    bool clearIssue = false,
    String? assignedGuestId,
    bool clearGuest = false,
    String? keyHolderGuestId,
    bool clearKey = false,
    CleaningChecklist? cleaning,
    bool clearCleaning = false,
    bool? suppliesStocked,
    bool? welcomeGift,
  }) => HotelRoom(
    roomId: roomId,
    roomNumber: roomNumber,
    roomType: roomType,
    floorNumber: floorNumber,
    roomState: roomState ?? this.roomState,
    cleanliness: (cleanliness ?? this.cleanliness).clamp(0, 100),
    maintenanceIssueId: clearIssue
        ? null
        : (maintenanceIssueId ?? this.maintenanceIssueId),
    assignedGuestId: clearGuest
        ? null
        : (assignedGuestId ?? this.assignedGuestId),
    keyHolderGuestId: clearKey
        ? null
        : (keyHolderGuestId ?? this.keyHolderGuestId),
    cleaning: clearCleaning ? null : (cleaning ?? this.cleaning),
    suppliesStocked: suppliesStocked ?? this.suppliesStocked,
    welcomeGift: welcomeGift ?? this.welcomeGift,
  );

  Map<String, dynamic> toJson() => {
    'roomId': roomId,
    'roomNumber': roomNumber,
    'roomType': roomType.name,
    'floorNumber': floorNumber,
    'roomState': roomState.name,
    'cleanliness': cleanliness,
    'maintenanceIssueId': maintenanceIssueId,
    'assignedGuestId': assignedGuestId,
    'keyHolderGuestId': keyHolderGuestId,
    'cleaning': cleaning?.toJson(),
    'suppliesStocked': suppliesStocked,
    'welcomeGift': welcomeGift,
  };

  factory HotelRoom.fromJson(Map<String, dynamic> j) => HotelRoom(
    roomId: j['roomId'] as String,
    roomNumber: intOf(j['roomNumber']),
    roomType: enumByName(RoomType.values, j['roomType'], RoomType.standard),
    floorNumber: intOf(j['floorNumber'], 1),
    roomState: enumByName(RoomState.values, j['roomState'], RoomState.ready),
    cleanliness: intOf(j['cleanliness'], 100),
    maintenanceIssueId: strOrNull(j['maintenanceIssueId']),
    assignedGuestId: strOrNull(j['assignedGuestId']),
    keyHolderGuestId: strOrNull(j['keyHolderGuestId']),
    cleaning: j['cleaning'] is Map
        ? CleaningChecklist.fromJson(mapOf(j['cleaning']))
        : null,
    suppliesStocked: boolOf(j['suppliesStocked'], true),
    welcomeGift: boolOf(j['welcomeGift']),
  );
}
