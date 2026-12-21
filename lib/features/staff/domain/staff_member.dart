import '../../../core/engine/enums.dart';
import '../../../core/utilities/json.dart';

class StaffMember {
  const StaffMember({
    required this.staffId,
    required this.name,
    required this.characterId,
    required this.role,
    this.skillLevel = 1,
    this.hired = false,
    this.assignedDepartment,
    this.currentTaskId,
    required this.unlockAfterMissions,
    required this.hireCost,
    this.skill = '',
  });

  final String staffId;
  final String name;
  final String characterId;
  final StaffRole role;
  final int skillLevel;
  final bool hired;
  final Department? assignedDepartment;
  final String? currentTaskId;
  final int unlockAfterMissions;
  final int hireCost;

  /// Short description of what they are good at.
  final String skill;

  StaffMember copyWith({
    int? skillLevel,
    bool? hired,
    Department? assignedDepartment,
    bool clearDepartment = false,
    String? currentTaskId,
    bool clearTask = false,
  }) => StaffMember(
    staffId: staffId,
    name: name,
    characterId: characterId,
    role: role,
    skillLevel: skillLevel ?? this.skillLevel,
    hired: hired ?? this.hired,
    assignedDepartment: clearDepartment
        ? null
        : (assignedDepartment ?? this.assignedDepartment),
    currentTaskId: clearTask ? null : (currentTaskId ?? this.currentTaskId),
    unlockAfterMissions: unlockAfterMissions,
    hireCost: hireCost,
    skill: skill,
  );

  Map<String, dynamic> toJson() => {
    'staffId': staffId,
    'name': name,
    'characterId': characterId,
    'role': role.name,
    'skillLevel': skillLevel,
    'hired': hired,
    'assignedDepartment': assignedDepartment?.name,
    'currentTaskId': currentTaskId,
    'unlockAfterMissions': unlockAfterMissions,
    'hireCost': hireCost,
    'skill': skill,
  };

  factory StaffMember.fromJson(Map<String, dynamic> j) => StaffMember(
    staffId: j['staffId'] as String,
    name: j['name'] as String,
    characterId: j['characterId'] as String,
    role: enumByName(StaffRole.values, j['role'], StaffRole.housekeeper),
    skillLevel: intOf(j['skillLevel'], 1),
    hired: boolOf(j['hired']),
    assignedDepartment: enumByNameOrNull(
      Department.values,
      j['assignedDepartment'],
    ),
    currentTaskId: strOrNull(j['currentTaskId']),
    unlockAfterMissions: intOf(j['unlockAfterMissions']),
    hireCost: intOf(j['hireCost']),
    skill: (j['skill'] as String?) ?? '',
  );
}
