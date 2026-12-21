import '../../../core/engine/enums.dart';
import '../../facilities/data/chore_catalog.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../../rooms/domain/room_state_manager.dart';
import '../../tasks/domain/hotel_task_manager.dart';
import 'maintenance_issue.dart';

class MaintenanceService {
  const MaintenanceService();

  static const _tasks = HotelTaskManager();
  static const _rooms = RoomStateManager();

  /// Reports an issue. Room issues only land on vacant rooms (ready or
  /// available), which then go to maintenance and can't be assigned.
  String? report(HotelBuilder b, IssueKind kind, {String? roomId}) {
    final home = issueHome[kind];
    String? targetRoom;
    if (home == null) {
      targetRoom =
          roomId ??
          b.rooms.values
              .where(
                (r) =>
                    r.isVacant &&
                    (r.roomState == RoomState.ready ||
                        r.roomState == RoomState.available),
              )
              .map((r) => r.roomId)
              .firstOrNull;
      if (targetRoom == null) return null;
      final r = b.rooms[targetRoom]!;
      if (!r.isVacant ||
          !(r.roomState == RoomState.ready ||
              r.roomState == RoomState.available)) {
        return null;
      }
    }
    final id = b.newId('i');
    final taskId = _tasks.create(
      b,
      type: TaskType.maintenance,
      department: Department.maintenance,
      roomId: targetRoom,
      facilityId: home,
      payload: id,
    );
    b.issues[id] = MaintenanceIssue(
      issueId: id,
      kind: kind,
      roomId: targetRoom,
      facilityId: home,
      taskId: taskId,
    );
    if (targetRoom != null) {
      _rooms.transition(b, targetRoom, RoomState.maintenance);
      b.rooms[targetRoom] = b.rooms[targetRoom]!.copyWith(
        maintenanceIssueId: id,
      );
    } else if (home != null) {
      final f = b.facilities[home];
      if (f != null) {
        b.facilities[home] = f.copyWith(condition: f.condition - 30);
      }
    }
    b.emit(GameEventType.issueReported, roomId: targetRoom, tags: [kind.name]);
    return id;
  }

  ActionResult apply(
    HotelState s,
    String issueId,
    int targetIndex, {
    ItemType? item,
  }) {
    final b = HotelBuilder(s);
    final issue = b.issues[issueId];
    if (issue == null || issue.fixed) return b.fail(Hint.alreadyDone);
    final steps = issueSteps[issue.kind]!;
    if (targetIndex < 0 || targetIndex >= steps.length) {
      return b.fail(Hint.notFound);
    }
    if (issue.doneTargets.contains(targetIndex)) {
      return b.fail(Hint.alreadyDone);
    }
    final step = steps[targetIndex];
    if (step.item != item) return b.fail(Hint.wrongItem);
    // Tool first: tap steps wait until the tool step before them is done.
    if (step.isTap &&
        targetIndex > 0 &&
        !issue.doneTargets.contains(targetIndex - 1)) {
      return b.fail(Hint.wrongStep);
    }
    final done = {...issue.doneTargets, targetIndex};
    _tasks.start(b, issue.taskId);
    _tasks.progress(b, issue.taskId, done.length / steps.length);
    b.emit(GameEventType.issueFixStep, tags: [issue.kind.name]);
    if (done.length < steps.length) {
      b.issues[issueId] = issue.copyWith(doneTargets: done);
      return b.ok();
    }
    b.issues[issueId] = issue.copyWith(doneTargets: done, fixed: true);
    _tasks.complete(b, issue.taskId);
    if (issue.roomId != null) {
      _rooms.transition(b, issue.roomId!, RoomState.available);
      b.rooms[issue.roomId!] = b.rooms[issue.roomId!]!.copyWith(
        clearIssue: true,
      );
      _tasks.create(
        b,
        type: TaskType.inspection,
        department: Department.housekeeping,
        roomId: issue.roomId,
      );
    }
    if (issue.facilityId != null) {
      final f = b.facilities[issue.facilityId!];
      if (f != null) {
        b.facilities[issue.facilityId!] = f.copyWith(condition: 100);
      }
    }
    b.emit(
      GameEventType.issueFixed,
      roomId: issue.roomId,
      tags: [issue.kind.name],
    );
    return b.ok();
  }

  /// Staff: fix every step of one issue.
  ActionResult fixAll(HotelState s, String issueId) {
    var st = s;
    final events = <dynamic>[];
    final issue = st.issue(issueId);
    if (issue == null) return ActionResult.fail(s, Hint.notFound);
    final steps = issueSteps[issue.kind]!;
    for (var i = 0; i < steps.length; i++) {
      if (issue.doneTargets.contains(i)) continue;
      final r = apply(st, issueId, i, item: steps[i].item);
      if (!r.ok) return ActionResult.fail(s, r.hint!);
      st = r.state;
      events.addAll(r.events);
    }
    return ActionResult(st, List.unmodifiable(events.cast()));
  }

  /// A rare, gentle surprise at night once the workshop is open.
  void maybeRandomIssue(HotelBuilder b) {
    if (!(b.facilities[FacilityId.workshop]?.unlocked ?? false)) return;
    if (b.issues.values.where((i) => !i.fixed).length >= 2) return;
    if (b.rng.nextInt(5) != 0) return;
    final kinds = IssueKind.values.where((k) {
      final home = issueHome[k];
      return home == null || (b.facilities[home]?.unlocked ?? false);
    }).toList();
    report(b, kinds[b.rng.nextInt(kinds.length)]);
  }
}
