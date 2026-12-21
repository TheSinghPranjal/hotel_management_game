import '../../../core/engine/enums.dart';
import '../../../core/utilities/json.dart';

class MaintenanceIssue {
  const MaintenanceIssue({
    required this.issueId,
    required this.kind,
    this.roomId,
    this.facilityId,
    this.doneTargets = const {},
    this.fixed = false,
    this.taskId,
  });

  final String issueId;
  final IssueKind kind;
  final String? roomId;
  final FacilityId? facilityId;
  final Set<int> doneTargets;
  final bool fixed;
  final String? taskId;

  MaintenanceIssue copyWith({Set<int>? doneTargets, bool? fixed}) =>
      MaintenanceIssue(
        issueId: issueId,
        kind: kind,
        roomId: roomId,
        facilityId: facilityId,
        doneTargets: doneTargets ?? this.doneTargets,
        fixed: fixed ?? this.fixed,
        taskId: taskId,
      );

  Map<String, dynamic> toJson() => {
    'issueId': issueId,
    'kind': kind.name,
    'roomId': roomId,
    'facilityId': facilityId?.name,
    'doneTargets': doneTargets.toList(),
    'fixed': fixed,
    'taskId': taskId,
  };

  factory MaintenanceIssue.fromJson(Map<String, dynamic> j) => MaintenanceIssue(
    issueId: j['issueId'] as String,
    kind: enumByName(IssueKind.values, j['kind'], IssueKind.bulb),
    roomId: strOrNull(j['roomId']),
    facilityId: enumByNameOrNull(FacilityId.values, j['facilityId']),
    doneTargets: intSet(j['doneTargets']),
    fixed: boolOf(j['fixed']),
    taskId: strOrNull(j['taskId']),
  );
}
