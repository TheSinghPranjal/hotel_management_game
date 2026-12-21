import '../../../core/engine/enums.dart';
import '../../../core/utilities/json.dart';

class HotelServiceTask {
  const HotelServiceTask({
    required this.taskId,
    required this.taskType,
    required this.department,
    this.guestId,
    this.roomId,
    this.facilityId,
    this.requiredItems = const {},
    this.deliveredItems = const {},
    this.progress = 0,
    required this.status,
    required this.startTime,
    this.completionTime,
    this.payload,
    this.note,
  });

  final String taskId;
  final TaskType taskType;
  final Department department;
  final String? guestId;
  final String? roomId;
  final FacilityId? facilityId;
  final Map<ItemType, int> requiredItems;
  final Map<ItemType, int> deliveredItems;
  final double progress;
  final TaskStatus status;
  final int startTime;
  final int? completionTime;

  /// Extra id: chore id, issue id, dish name, table index…
  final String? payload;

  /// Short note shown on the task rail (e.g. "needs towels").
  final String? note;

  HotelServiceTask copyWith({
    Map<ItemType, int>? requiredItems,
    Map<ItemType, int>? deliveredItems,
    double? progress,
    TaskStatus? status,
    int? completionTime,
    String? roomId,
    String? note,
    bool clearNote = false,
  }) => HotelServiceTask(
    taskId: taskId,
    taskType: taskType,
    department: department,
    guestId: guestId,
    roomId: roomId ?? this.roomId,
    facilityId: facilityId,
    requiredItems: requiredItems ?? this.requiredItems,
    deliveredItems: deliveredItems ?? this.deliveredItems,
    progress: (progress ?? this.progress).clamp(0, 1).toDouble(),
    status: status ?? this.status,
    startTime: startTime,
    completionTime: completionTime ?? this.completionTime,
    payload: payload,
    note: clearNote ? null : (note ?? this.note),
  );

  Map<String, dynamic> toJson() => {
    'taskId': taskId,
    'taskType': taskType.name,
    'department': department.name,
    'guestId': guestId,
    'roomId': roomId,
    'facilityId': facilityId?.name,
    'requiredItems': itemMapToJson(requiredItems),
    'deliveredItems': itemMapToJson(deliveredItems),
    'progress': progress,
    'status': status.name,
    'startTime': startTime,
    'completionTime': completionTime,
    'payload': payload,
    'note': note,
  };

  factory HotelServiceTask.fromJson(Map<String, dynamic> j) => HotelServiceTask(
    taskId: j['taskId'] as String,
    taskType: enumByName(TaskType.values, j['taskType'], TaskType.roomService),
    department: enumByName(
      Department.values,
      j['department'],
      Department.reception,
    ),
    guestId: strOrNull(j['guestId']),
    roomId: strOrNull(j['roomId']),
    facilityId: enumByNameOrNull(FacilityId.values, j['facilityId']),
    requiredItems: itemMapFromJson(j['requiredItems']),
    deliveredItems: itemMapFromJson(j['deliveredItems']),
    progress: doubleOf(j['progress']),
    status: enumByName(TaskStatus.values, j['status'], TaskStatus.available),
    startTime: intOf(j['startTime']),
    completionTime: j['completionTime'] is num
        ? (j['completionTime'] as num).toInt()
        : null,
    payload: strOrNull(j['payload']),
    note: strOrNull(j['note']),
  );
}
