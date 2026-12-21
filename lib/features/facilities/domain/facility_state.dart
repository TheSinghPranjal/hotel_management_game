import '../../../core/engine/enums.dart';
import '../../../core/utilities/json.dart';

/// A half-finished chore (resumable after leaving the area or restarting).
class ChoreProgress {
  const ChoreProgress({
    required this.choreId,
    this.doneTargets = const {},
    this.taskId,
  });

  final String choreId;
  final Set<int> doneTargets;
  final String? taskId;

  ChoreProgress withTarget(int i) => ChoreProgress(
    choreId: choreId,
    doneTargets: {...doneTargets, i},
    taskId: taskId,
  );

  Map<String, dynamic> toJson() => {
    'choreId': choreId,
    'doneTargets': doneTargets.toList(),
    'taskId': taskId,
  };

  factory ChoreProgress.fromJson(Map<String, dynamic> j) => ChoreProgress(
    choreId: j['choreId'] as String,
    doneTargets: intSet(j['doneTargets']),
    taskId: strOrNull(j['taskId']),
  );
}

class FacilityState {
  const FacilityState({
    required this.facilityId,
    this.unlocked = false,
    this.condition = 80,
    this.activeChore,
    this.choresDone = 0,
  });

  final FacilityId facilityId;
  final bool unlocked;
  final int condition;
  final ChoreProgress? activeChore;
  final int choresDone;

  FacilityState copyWith({
    bool? unlocked,
    int? condition,
    ChoreProgress? activeChore,
    bool clearChore = false,
    int? choresDone,
  }) => FacilityState(
    facilityId: facilityId,
    unlocked: unlocked ?? this.unlocked,
    condition: (condition ?? this.condition).clamp(0, 100),
    activeChore: clearChore ? null : (activeChore ?? this.activeChore),
    choresDone: choresDone ?? this.choresDone,
  );

  Map<String, dynamic> toJson() => {
    'facilityId': facilityId.name,
    'unlocked': unlocked,
    'condition': condition,
    'activeChore': activeChore?.toJson(),
    'choresDone': choresDone,
  };

  factory FacilityState.fromJson(Map<String, dynamic> j) => FacilityState(
    facilityId: enumByName(
      FacilityId.values,
      j['facilityId'],
      FacilityId.lobby,
    ),
    unlocked: boolOf(j['unlocked']),
    condition: intOf(j['condition'], 80),
    activeChore: j['activeChore'] is Map
        ? ChoreProgress.fromJson(mapOf(j['activeChore']))
        : null,
    choresDone: intOf(j['choresDone']),
  );
}
