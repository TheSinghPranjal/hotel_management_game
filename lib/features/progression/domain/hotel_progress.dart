import '../../../core/engine/enums.dart';
import '../../../core/utilities/json.dart';

/// Global progress, shared by every hotel property.
class HotelProgress {
  const HotelProgress({
    this.coins = 30,
    this.stars = 0,
    this.reputation = 10,
    this.completedMissions = const {},
    this.rewardedMissions = const {},
    this.activeMissionId,
    this.missionCounters = const {},
    this.unlockedProperties = const {'garden_inn'},
    this.tutorialsSeen = const {},
    this.challengeBest = const {},
    this.totalCoinsEarned = 0,
  });

  final int coins;
  final int stars;
  final int reputation;
  final Set<String> completedMissions;
  final Set<String> rewardedMissions;
  final String? activeMissionId;

  /// Objective index → progress count for the active mission.
  final Map<String, int> missionCounters;
  final Set<String> unlockedProperties;
  final Set<String> tutorialsSeen;
  final Map<String, int> challengeBest;
  final int totalCoinsEarned;

  int get hotelRating => (1 + reputation ~/ 25).clamp(1, 5);

  /// Campaign missions completed (story/challenge excluded).
  int get missionsCompleted =>
      completedMissions.where((m) => m.startsWith('m')).length;

  HotelProgress copyWith({
    int? coins,
    int? stars,
    int? reputation,
    Set<String>? completedMissions,
    Set<String>? rewardedMissions,
    String? activeMissionId,
    bool clearActive = false,
    Map<String, int>? missionCounters,
    Set<String>? unlockedProperties,
    Set<String>? tutorialsSeen,
    Map<String, int>? challengeBest,
    int? totalCoinsEarned,
  }) => HotelProgress(
    coins: coins ?? this.coins,
    stars: stars ?? this.stars,
    reputation: (reputation ?? this.reputation).clamp(0, 100),
    completedMissions: completedMissions ?? this.completedMissions,
    rewardedMissions: rewardedMissions ?? this.rewardedMissions,
    activeMissionId: clearActive
        ? null
        : (activeMissionId ?? this.activeMissionId),
    missionCounters: missionCounters ?? this.missionCounters,
    unlockedProperties: unlockedProperties ?? this.unlockedProperties,
    tutorialsSeen: tutorialsSeen ?? this.tutorialsSeen,
    challengeBest: challengeBest ?? this.challengeBest,
    totalCoinsEarned: totalCoinsEarned ?? this.totalCoinsEarned,
  );

  Map<String, dynamic> toJson() => {
    'coins': coins,
    'stars': stars,
    'reputation': reputation,
    'completedMissions': completedMissions.toList(),
    'rewardedMissions': rewardedMissions.toList(),
    'activeMissionId': activeMissionId,
    'missionCounters': missionCounters,
    'unlockedProperties': unlockedProperties.toList(),
    'tutorialsSeen': tutorialsSeen.toList(),
    'challengeBest': challengeBest,
    'totalCoinsEarned': totalCoinsEarned,
  };

  factory HotelProgress.fromJson(Map<String, dynamic> j) => HotelProgress(
    coins: intOf(j['coins'], 30),
    stars: intOf(j['stars']),
    reputation: intOf(j['reputation'], 10),
    completedMissions: stringList(j['completedMissions']).toSet(),
    rewardedMissions: stringList(j['rewardedMissions']).toSet(),
    activeMissionId: strOrNull(j['activeMissionId']),
    missionCounters: {
      for (final e in mapOf(j['missionCounters']).entries)
        e.key: intOf(e.value),
    },
    unlockedProperties: {'garden_inn', ...stringList(j['unlockedProperties'])},
    tutorialsSeen: stringList(j['tutorialsSeen']).toSet(),
    challengeBest: {
      for (final e in mapOf(j['challengeBest']).entries) e.key: intOf(e.value),
    },
    totalCoinsEarned: intOf(j['totalCoinsEarned']),
  );
}

/// Facility unlock thresholds (campaign missions completed).
const Map<FacilityId, int> facilityUnlocks = {
  FacilityId.lobby: 0,
  FacilityId.rooms: 0,
  FacilityId.laundry: 16,
  FacilityId.restaurant: 21,
  FacilityId.pool: 40,
  FacilityId.spa: 45,
  FacilityId.playroom: 48,
  FacilityId.workshop: 56,
  FacilityId.garden: 61,
  FacilityId.rooftop: 65,
};

/// Floor unlock thresholds.
const Map<int, int> floorUnlocks = {1: 0, 2: 61, 3: 71};

class HotelProgressManager {
  const HotelProgressManager();

  bool facilityUnlocked(FacilityId f, int completed) =>
      completed >= (facilityUnlocks[f] ?? 999);

  bool floorUnlocked(int floor, int completed) =>
      completed >= (floorUnlocks[floor] ?? 999);

  int unlockAt(FacilityId f) => facilityUnlocks[f] ?? 999;
}
