import '../../../core/engine/enums.dart';
import '../../../core/engine/game_event.dart';
import '../../facilities/domain/facility_chore_service.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../../housekeeping/domain/housekeeping_service.dart';
import '../../luggage/domain/luggage_service.dart';
import '../../maintenance/domain/maintenance_service.dart';
import '../../reception/domain/reception_service.dart';
import '../../restaurant/domain/restaurant_service.dart';
import 'staff_member.dart';

const List<StaffMember> staffRoster = [
  StaffMember(
    staffId: 'st_housekeeper',
    name: 'Daisy',
    characterId: 'daisy_sheep',
    role: StaffRole.housekeeper,
    unlockAfterMissions: 52,
    hireCost: 40,
    skill: 'Makes beds super fluffy',
  ),
  StaffMember(
    staffId: 'st_bellhop',
    name: 'Benny',
    characterId: 'benny_beaver',
    role: StaffRole.bellhop,
    unlockAfterMissions: 58,
    hireCost: 50,
    skill: 'Carries three bags at once',
  ),
  StaffMember(
    staffId: 'st_receptionist',
    name: 'Rosa',
    characterId: 'rosa_raccoon',
    role: StaffRole.receptionist,
    unlockAfterMissions: 64,
    hireCost: 60,
    skill: 'Remembers every guest',
  ),
  StaffMember(
    staffId: 'st_chef',
    name: 'Barnaby',
    characterId: 'barnaby_bear',
    role: StaffRole.chef,
    unlockAfterMissions: 70,
    hireCost: 70,
    skill: 'Fluffiest pancakes',
  ),
  StaffMember(
    staffId: 'st_waiter',
    name: 'Pip',
    characterId: 'pip_squirrel',
    role: StaffRole.waiter,
    unlockAfterMissions: 70,
    hireCost: 60,
    skill: 'Never spills a drop',
  ),
  StaffMember(
    staffId: 'st_pool',
    name: 'Fin',
    characterId: 'fin_otter',
    role: StaffRole.poolAttendant,
    unlockAfterMissions: 75,
    hireCost: 70,
    skill: 'Keeps the pool safe',
  ),
  StaffMember(
    staffId: 'st_maintenance',
    name: 'Gus',
    characterId: 'gus_goat',
    role: StaffRole.maintenanceWorker,
    unlockAfterMissions: 80,
    hireCost: 80,
    skill: 'Fixes anything gently',
  ),
];

/// Hiring, assigning and simple automatic routines. The player can always do
/// the same work by hand.
class StaffManager {
  const StaffManager();

  static const _reception = ReceptionService();
  static const _luggage = LuggageService();
  static const _housekeeping = HousekeepingService();
  static const _inspection = RoomInspectionService();
  static const _restaurant = RestaurantService();
  static const _chores = FacilityChoreService();
  static const _maintenance = MaintenanceService();

  bool isUnlocked(StaffMember m, int missionsCompleted) =>
      missionsCompleted >= m.unlockAfterMissions;

  /// Coins are handled by the engine (global progress); this only flips the
  /// hotel-local flag.
  ActionResult hire(HotelState s, String staffId) {
    final b = HotelBuilder(s);
    final m = b.staff[staffId];
    if (m == null) return b.fail(Hint.notFound);
    if (m.hired) return b.fail(Hint.alreadyDone);
    b.staff[staffId] = m.copyWith(hired: true);
    b.emit(GameEventType.staffHired, tags: [m.role.name]);
    return b.ok();
  }

  ActionResult assign(HotelState s, String staffId, Department? department) {
    final b = HotelBuilder(s);
    final m = b.staff[staffId];
    if (m == null) return b.fail(Hint.notFound);
    if (!m.hired) return b.fail(Hint.notUnlocked);
    b.staff[staffId] = department == null
        ? m.copyWith(clearDepartment: true, clearTask: true)
        : m.copyWith(assignedDepartment: department);
    if (department != null) {
      b.emit(GameEventType.staffAssigned, tags: [m.role.name, department.name]);
    }
    return b.ok();
  }

  /// One shift: each assigned staff member does one routine job.
  ActionResult runShift(HotelState s) {
    var st = s;
    final events = <GameEvent>[];
    void take(ActionResult r) {
      if (!r.ok) return;
      st = r.state;
      events.addAll(r.events.map((e) => e.asStaff()));
    }

    for (final m in s.staff) {
      if (!m.hired || m.assignedDepartment == null) continue;
      if (m.assignedDepartment != m.role.homeDepartment) continue;
      switch (m.role) {
        case StaffRole.receptionist:
          final g = st.guests
              .where(
                (g) =>
                    g.guestStatus == GuestStatus.waitingAtDesk ||
                    g.guestStatus == GuestStatus.checkingIn,
              )
              .firstOrNull;
          if (g != null && g.assignedRoomId == null) {
            take(_reception.quickCheckIn(st, g.guestId));
          }
        case StaffRole.bellhop:
          take(_luggage.deliverAll(st));
        case StaffRole.housekeeper:
          final room = st.rooms
              .where(
                (r) =>
                    r.roomState == RoomState.needsCleaning ||
                    r.roomState == RoomState.cleaning ||
                    r.roomState == RoomState.inspection ||
                    r.roomState == RoomState.available,
              )
              .firstOrNull;
          if (room == null) break;
          if (room.roomState != RoomState.inspection &&
              room.roomState != RoomState.available) {
            final r = _housekeeping.cleanAll(st, room.roomId);
            if (!r.ok) break; // missing supplies: leave it for the player
            take(r);
          }
          take(_inspection.inspect(st, room.roomId));
        case StaffRole.chef:
          final waiting = st.restaurant.tables
              .where((t) => t.phase == TablePhase.waiting && t.order != null)
              .map((t) => t.order!)
              .where((o) => recipes.containsKey(o))
              .where((o) => (st.restaurant.prepared[o] ?? 0) == 0)
              .firstOrNull;
          if (waiting != null) {
            var r = _restaurant.startCooking(st, waiting);
            take(r);
            for (final step in recipes[waiting]!) {
              r = _restaurant.cookStep(st, step.item);
              take(r);
            }
          }
        case StaffRole.waiter:
          final tables = st.restaurant.tables;
          final dirty = tables
              .where((t) => t.phase == TablePhase.dirty)
              .firstOrNull;
          if (dirty != null) {
            take(_restaurant.clearTable(st, dirty.index));
            take(_restaurant.washDish(st));
          } else {
            for (final t in tables) {
              if (t.phase != TablePhase.waiting) continue;
              final r = _restaurant.serve(st, t.index, t.order!);
              if (r.ok) {
                take(r);
                break;
              }
            }
          }
        case StaffRole.poolAttendant:
          if (st.facilities[FacilityId.pool]?.activeChore != null) {
            take(_chores.finishActive(st, FacilityId.pool));
          }
        case StaffRole.maintenanceWorker:
          final issue = st.issues.where((i) => !i.fixed).firstOrNull;
          if (issue != null) take(_maintenance.fixAll(st, issue.issueId));
      }
    }
    if (events.isEmpty) return ActionResult.fail(s, Hint.nothingToDo);
    return ActionResult(st, List.unmodifiable(events));
  }
}
