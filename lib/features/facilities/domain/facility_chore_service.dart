import '../../../core/engine/enums.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../../tasks/domain/hotel_task_manager.dart';
import '../data/chore_catalog.dart';
import 'facility_state.dart';

Department departmentOf(FacilityId f) => switch (f) {
  FacilityId.lobby => Department.reception,
  FacilityId.rooms => Department.housekeeping,
  FacilityId.laundry => Department.laundry,
  FacilityId.restaurant => Department.restaurant,
  FacilityId.pool => Department.pool,
  FacilityId.spa => Department.spa,
  FacilityId.playroom => Department.playroom,
  FacilityId.workshop => Department.maintenance,
  FacilityId.garden => Department.garden,
  FacilityId.rooftop => Department.events,
};

/// Generic drag/tap chore engine shared by the lobby, pool, spa, playroom,
/// garden, rooftop and laundry supply shelf.
class FacilityChoreService {
  const FacilityChoreService();

  static const _tasks = HotelTaskManager();

  ActionResult start(HotelState s, FacilityId facility, String choreId) {
    final b = HotelBuilder(s);
    final f = b.facilities[facility];
    if (f == null || !f.unlocked) return b.fail(Hint.notUnlocked);
    final def = choreById(choreId);
    if (def == null || def.facility != facility) return b.fail(Hint.notFound);
    if (f.activeChore?.choreId == choreId) return ActionResult(s, const []);
    if (f.activeChore != null) _tasks.cancel(b, f.activeChore!.taskId);
    final taskId = _tasks.create(
      b,
      type: TaskType.facilityChore,
      department: departmentOf(facility),
      facilityId: facility,
      payload: choreId,
      status: TaskStatus.inProgress,
    );
    b.facilities[facility] = f.copyWith(
      activeChore: ChoreProgress(choreId: choreId, taskId: taskId),
    );
    return b.ok();
  }

  /// One target finished (item dropped or tapped enough times).
  ActionResult apply(
    HotelState s,
    FacilityId facility,
    int targetIndex, {
    ItemType? item,
  }) {
    final b = HotelBuilder(s);
    final f = b.facilities[facility];
    final progress = f?.activeChore;
    if (f == null || progress == null) return b.fail(Hint.nothingToDo);
    final def = choreById(progress.choreId)!;
    if (targetIndex < 0 || targetIndex >= def.targets.length) {
      return b.fail(Hint.notFound);
    }
    if (progress.doneTargets.contains(targetIndex)) {
      return b.fail(Hint.alreadyDone);
    }
    final target = def.targets[targetIndex];
    if (target.item != item) return b.fail(Hint.wrongItem);
    final next = progress.withTarget(targetIndex);
    _tasks.start(b, progress.taskId);
    _tasks.progress(
      b,
      progress.taskId,
      next.doneTargets.length / def.targets.length,
    );
    b.emit(GameEventType.choreStep, tags: [facility.name]);
    if (next.doneTargets.length == def.targets.length) {
      _tasks.complete(b, progress.taskId);
      b.facilities[facility] = f.copyWith(
        clearChore: true,
        condition: f.condition + 20,
        choresDone: f.choresDone + 1,
      );
      _onComplete(b, def);
      b.emit(
        GameEventType.choreDone,
        tags: [facility.name, '${facility.name}:${def.id}'],
      );
    } else {
      b.facilities[facility] = f.copyWith(activeChore: next);
    }
    return b.ok();
  }

  void _onComplete(HotelBuilder b, ChoreDef def) {
    if (def.id == 'restock_supplies') {
      b.addStock(ItemType.soap, 6);
      b.addStock(ItemType.toiletPaper, 6);
    }
    // Guests enjoy facilities that were just cared for.
    if (def.facility != FacilityId.laundry) {
      for (final g in b.guests.values.toList()) {
        if (g.guestStatus == GuestStatus.inRoom && !g.visitedFacility) {
          b.guests[g.guestId] = g.copyWith(
            visitedFacility: true,
            satisfaction: g.satisfaction + 4,
          );
          break;
        }
      }
    }
  }

  /// Completes the whole active chore (used by staff).
  ActionResult finishActive(HotelState s, FacilityId facility) {
    var st = s;
    final events = <dynamic>[];
    final p = st.facilities[facility]?.activeChore;
    if (p == null) return ActionResult.fail(s, Hint.nothingToDo);
    final def = choreById(p.choreId)!;
    for (var i = 0; i < def.targets.length; i++) {
      if (p.doneTargets.contains(i)) continue;
      final r = apply(st, facility, i, item: def.targets[i].item);
      if (!r.ok) break;
      st = r.state;
      events.addAll(r.events);
    }
    return ActionResult(st, List.unmodifiable(events.cast()));
  }
}
