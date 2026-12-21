import '../../../core/engine/enums.dart';
import '../../hotel_world/domain/hotel_state.dart';
import 'hotel_service_task.dart';

/// Creates tasks and moves them through their state machine. Every task is
/// independent, so many activities can be open at once.
class HotelTaskManager {
  const HotelTaskManager();

  String create(
    HotelBuilder b, {
    required TaskType type,
    required Department department,
    String? guestId,
    String? roomId,
    FacilityId? facilityId,
    Map<ItemType, int> requiredItems = const {},
    String? payload,
    TaskStatus status = TaskStatus.available,
  }) {
    final id = b.newId('t');
    b.tasks[id] = HotelServiceTask(
      taskId: id,
      taskType: type,
      department: department,
      guestId: guestId,
      roomId: roomId,
      facilityId: facilityId,
      requiredItems: requiredItems,
      status: status,
      startTime: b.tick,
      payload: payload,
    );
    return id;
  }

  /// Marks a task as being worked on. Returns false for unknown/closed tasks.
  bool start(HotelBuilder b, String? id) {
    final t = b.tasks[id];
    if (t == null || !t.status.isOpen) return false;
    if (t.status == TaskStatus.available ||
        t.status == TaskStatus.paused ||
        t.status == TaskStatus.pending) {
      b.tasks[t.taskId] = t.copyWith(status: TaskStatus.inProgress);
    }
    return true;
  }

  void progress(HotelBuilder b, String? id, double value, {String? note}) {
    final t = b.tasks[id];
    if (t == null || !t.status.isOpen) return;
    b.tasks[t.taskId] = t.copyWith(
      progress: value,
      status: t.status == TaskStatus.ready
          ? TaskStatus.ready
          : TaskStatus.inProgress,
      note: note,
      clearNote: note == null,
    );
  }

  void markReady(HotelBuilder b, String? id) {
    final t = b.tasks[id];
    if (t == null || !t.status.isOpen) return;
    b.tasks[t.taskId] = t.copyWith(status: TaskStatus.ready, progress: 1);
  }

  void makeAvailable(HotelBuilder b, String? id) {
    final t = b.tasks[id];
    if (t == null || t.status != TaskStatus.pending) return;
    b.tasks[t.taskId] = t.copyWith(status: TaskStatus.available);
  }

  /// Completes a task exactly once. Returns false if it was already closed —
  /// callers use this to avoid paying rewards twice.
  bool complete(HotelBuilder b, String? id) {
    final t = b.tasks[id];
    if (t == null || !t.status.isOpen) return false;
    b.tasks[t.taskId] = t.copyWith(
      status: TaskStatus.completed,
      progress: 1,
      completionTime: b.tick,
      clearNote: true,
    );
    return true;
  }

  bool cancel(HotelBuilder b, String? id) {
    final t = b.tasks[id];
    if (t == null || !t.status.isOpen) return false;
    b.tasks[t.taskId] = t.copyWith(
      status: TaskStatus.cancelled,
      completionTime: b.tick,
    );
    return true;
  }

  void cancelForGuest(HotelBuilder b, String guestId) {
    for (final t in b.tasks.values.toList()) {
      if (t.guestId == guestId && t.status.isOpen) cancel(b, t.taskId);
    }
  }

  /// Pauses in-progress tasks of the given departments (player left the area).
  ActionResult pauseDepartments(HotelState s, Set<Department> departments) {
    final b = HotelBuilder(s);
    var changed = false;
    for (final t in b.tasks.values.toList()) {
      if (t.status == TaskStatus.inProgress &&
          departments.contains(t.department)) {
        b.tasks[t.taskId] = t.copyWith(status: TaskStatus.paused);
        changed = true;
      }
    }
    if (!changed) return ActionResult(s, const []);
    b.tick = s.tick;
    return b.ok();
  }

  HotelServiceTask? openTaskFor(
    HotelState s, {
    required TaskType type,
    String? guestId,
    String? roomId,
    String? payload,
  }) {
    for (final t in s.tasks) {
      if (!t.status.isOpen || t.taskType != type) continue;
      if (guestId != null && t.guestId != guestId) continue;
      if (roomId != null && t.roomId != roomId) continue;
      if (payload != null && t.payload != payload) continue;
      return t;
    }
    return null;
  }

  HotelServiceTask? openTaskForB(
    HotelBuilder b, {
    required TaskType type,
    String? guestId,
    String? roomId,
    String? payload,
  }) {
    for (final t in b.tasks.values) {
      if (!t.status.isOpen || t.taskType != type) continue;
      if (guestId != null && t.guestId != guestId) continue;
      if (roomId != null && t.roomId != roomId) continue;
      if (payload != null && t.payload != payload) continue;
      return t;
    }
    return null;
  }
}
