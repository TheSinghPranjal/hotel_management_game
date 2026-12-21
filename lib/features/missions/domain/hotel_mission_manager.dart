import '../../../core/engine/enums.dart';
import '../../../core/engine/game_event.dart';
import '../../guests/domain/guest_manager.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../../housekeeping/domain/housekeeping_service.dart';
import '../../laundry/domain/laundry_service.dart';
import '../../maintenance/domain/maintenance_service.dart';
import '../../progression/domain/hotel_progress.dart';
import '../../progression/domain/hotel_upgrade_manager.dart';
import '../../restaurant/domain/restaurant_service.dart';
import '../../restaurant/domain/restaurant_state.dart';
import '../../rooms/domain/entities/hotel_room.dart';
import '../data/mission_catalog.dart';
import 'hotel_mission.dart';

class _Need {
  _Need(this.type, this.capacity, this.kind, [this.spec, this.issue]);
  final RoomType? type;
  final int capacity;
  final String kind; // arrival | stayer | departing | dirty | issue
  final GuestSpawn? spec;
  final IssueKind? issue;
}

/// Mission catalogue access, seeding, objective counting and completion.
class HotelMissionManager {
  const HotelMissionManager();

  static const _guests = GuestManager();
  static const _housekeeping = HousekeepingService();
  static const _restaurant = RestaurantService();
  static const _maintenance = MaintenanceService();
  static const _laundry = LaundryService();

  List<HotelMission> get campaign => campaignMissions;

  bool isUnlocked(HotelProgress p, HotelMission m) {
    switch (m.kind) {
      case MissionKind.campaign:
        return m.unlockAfter == null ||
            p.completedMissions.contains(m.unlockAfter);
      case MissionKind.story:
      case MissionKind.challenge:
        return p.missionsCompleted >= m.requiresMissions;
    }
  }

  /// The next campaign mission to play (null when all 100 are done).
  HotelMission? nextCampaign(HotelProgress p) {
    for (final m in campaignMissions) {
      if (!p.completedMissions.contains(m.missionId)) return m;
    }
    return null;
  }

  String counterKey(int i) => 'o$i';

  int progressOf(HotelProgress p, int i) =>
      p.missionCounters[counterKey(i)] ?? 0;

  bool isComplete(HotelProgress p, HotelMission m) {
    for (var i = 0; i < m.objectives.length; i++) {
      if (progressOf(p, i) < m.objectives[i].count) return false;
    }
    return true;
  }

  /// Index of the objective to work on now (sequential missions).
  int currentObjective(HotelProgress p, HotelMission m) {
    for (var i = 0; i < m.objectives.length; i++) {
      if (progressOf(p, i) < m.objectives[i].count) return i;
    }
    return m.objectives.length;
  }

  /// Applies events to the active mission's counters.
  Map<String, int> count(
    HotelProgress p,
    HotelMission m,
    List<GameEvent> events,
  ) {
    final counters = Map<String, int>.of(p.missionCounters);
    for (final e in events) {
      for (var i = 0; i < m.objectives.length; i++) {
        final ob = m.objectives[i];
        final key = counterKey(i);
        final have = counters[key] ?? 0;
        if (have >= ob.count) continue;
        if (m.sequential) {
          // Only the current step counts in a story.
          var cur = 0;
          while (cur < m.objectives.length &&
              (counters[counterKey(cur)] ?? 0) >= m.objectives[cur].count) {
            cur++;
          }
          if (cur != i) continue;
        }
        if (ob.matches(e)) {
          counters[key] = (have + e.amountFor(ob)).clamp(0, ob.count);
          break; // one event feeds one objective
        }
      }
    }
    return counters;
  }

  /// Counters a mission starts with (upgrades already maxed count as done).
  Map<String, int> initialCounters(HotelMission m, HotelState s) {
    final c = <String, int>{};
    for (var i = 0; i < m.objectives.length; i++) {
      final o = m.objectives[i];
      if (o.type == ObjectiveType.upgrade && o.filter != null) {
        final t = UpgradeTarget.values
            .where((u) => u.name == o.filter)
            .firstOrNull;
        if (t != null && s.upgradeLevel(t) >= HotelUpgradeManager.maxLevel) {
          c[counterKey(i)] = o.count;
        }
      }
    }
    return c;
  }

  // ------------------------------------------------------------------ seeding

  /// Creates the guests, mess, diners and issues the mission needs. Rooms are
  /// freed with a gentle reset if leftover guests are in the way.
  void seed(HotelBuilder b, HotelMission m) {
    final s = m.seeds;
    final needs = <_Need>[
      for (final a in s.arrivals)
        _Need(a.roomTypeRequired ? a.roomType : null, a.party, 'arrival', a),
      for (final a in s.stayers) _Need(a.roomType, a.party, 'stayer', a),
      for (final a in s.departing) _Need(a.roomType, a.party, 'departing', a),
      for (final t in s.dirtyRooms) _Need(t, 1, 'dirty'),
      for (final i in s.issues)
        if (MissionSeeds.isRoomIssue(i)) _Need(null, 1, 'issue', null, i),
    ];
    Map<int, String>? plan;
    for (var attempt = 0; attempt < 24; attempt++) {
      plan = _allocate(b, needs);
      if (plan != null) break;
      if (!_freeOne(b, m, needs)) break;
    }
    plan ??= <int, String>{};
    for (var i = 0; i < needs.length; i++) {
      final n = needs[i];
      final roomId = plan[i];
      switch (n.kind) {
        case 'arrival':
          _guests.spawnArrival(b, n.spec!, missionId: m.missionId);
        case 'stayer':
          if (roomId != null) {
            _guests.spawnStayer(
              b,
              _stayLong(n.spec!),
              roomId,
              missionId: m.missionId,
            );
          }
        case 'departing':
          if (roomId != null) {
            _guests.spawnDeparting(b, n.spec!, roomId, missionId: m.missionId);
          }
        case 'dirty':
          if (roomId != null) {
            _housekeeping.receiveRoom(b, roomId, fromCheckout: false);
          }
        case 'issue':
          if (roomId != null) _maintenance.report(b, n.issue!, roomId: roomId);
      }
    }
    for (final i in s.issues) {
      if (!MissionSeeds.isRoomIssue(i)) _maintenance.report(b, i);
    }
    // Restaurant
    if (s.diners.isNotEmpty || s.dirtyTables > 0) {
      final free = b.restaurant.tables
          .where((t) => t.phase == TablePhase.empty)
          .length;
      if (free < s.diners.length + s.dirtyTables) {
        // Gently clear tables left over from earlier days.
        for (final t in b.restaurant.tables) {
          if (t.phase != TablePhase.empty && t.guestId != null) {
            final g = b.guests[t.guestId];
            if (g != null && g.guestType == GuestType.visitor) {
              b.guests[g.guestId] = g.copyWith(
                guestStatus: GuestStatus.departed,
              );
            }
          }
          for (final task in b.tasks.values.toList()) {
            if (task.taskType == TaskType.restaurantOrder &&
                task.status.isOpen) {
              b.tasks[task.taskId] = task.copyWith(
                status: TaskStatus.cancelled,
                completionTime: b.tick,
              );
            }
          }
        }
        b.restaurant = b.restaurant.copyWith(
          tables: List.generate(
            b.restaurant.tables.length,
            (i) => TableState(index: i),
          ),
        );
      }
    }
    for (final d in s.diners) {
      _restaurant.seatDiner(b, d);
    }
    if (s.dirtyTables > 0) {
      final tables = List.of(b.restaurant.tables);
      var left = s.dirtyTables;
      for (var i = 0; i < tables.length && left > 0; i++) {
        if (tables[i].phase == TablePhase.empty) {
          tables[i] = TableState(index: i, phase: TablePhase.dirty);
          left--;
        }
      }
      b.restaurant = b.restaurant.copyWith(tables: tables);
    }
    if (s.dirtyDishes > 0) {
      b.restaurant = b.restaurant.copyWith(
        dirtyDishes: b.restaurant.dirtyDishes + s.dirtyDishes,
      );
    }
    if (s.emptyBuffet.isNotEmpty) {
      final buffet = Map.of(b.restaurant.buffet);
      for (final f in s.emptyBuffet) {
        buffet[f] = 0;
      }
      b.restaurant = b.restaurant.copyWith(buffet: buffet);
    }
    if (s.dirtyTowels + s.dirtySheets > 0) {
      _laundry.addDirty(b, towels: s.dirtyTowels, sheets: s.dirtySheets);
    }
    m.requiredSupplies.forEach((item, need) {
      if (b.stock(item) < need) b.inventory[item] = need;
    });
  }

  GuestSpawn _stayLong(GuestSpawn g) => GuestSpawn(
    characterId: g.characterId,
    type: g.type,
    partySize: g.partySize,
    roomType: g.roomType,
    roomTypeRequired: g.roomTypeRequired,
    nights: g.nights < 2 ? 2 : g.nights,
    requests: g.requests,
    luggage: g.luggage,
  );

  bool _fits(HotelRoom r, _Need n) =>
      r.capacity >= n.capacity && (n.type == null || r.roomType == n.type);

  /// Greedy matching of needs to vacant ready rooms; typed needs first.
  Map<int, String>? _allocate(HotelBuilder b, List<_Need> needs) {
    final free =
        b.rooms.values
            .where((r) => r.roomState == RoomState.ready && r.isVacant)
            .toList()
          ..sort((a, c) => a.capacity.compareTo(c.capacity));
    final order = List.generate(needs.length, (i) => i)
      ..sort((a, c) {
        final ta = needs[a].type == null ? 1 : 0;
        final tc = needs[c].type == null ? 1 : 0;
        if (ta != tc) return ta - tc;
        return needs[c].capacity.compareTo(needs[a].capacity);
      });
    final plan = <int, String>{};
    final used = <String>{};
    for (final i in order) {
      final n = needs[i];
      // Non-typed small needs should prefer plain rooms over special ones.
      final room = free
          .where((r) => !used.contains(r.roomId) && _fits(r, n))
          .firstOrNull;
      if (room == null) return null;
      used.add(room.roomId);
      plan[i] = room.roomId;
    }
    return plan;
  }

  /// Frees one room: first tidy rooms stuck in housekeeping/inspection, then
  /// let a guest from an earlier mission leave happily.
  bool _freeOne(HotelBuilder b, HotelMission m, List<_Need> needs) {
    bool usefulFor(HotelRoom r) => needs.any((n) => _fits(r, n));
    for (final r in b.rooms.values.toList()) {
      if (r.isVacant &&
          usefulFor(r) &&
          (r.roomState == RoomState.needsCleaning ||
              r.roomState == RoomState.cleaning ||
              r.roomState == RoomState.inspection ||
              r.roomState == RoomState.available)) {
        b.rooms[r.roomId] = r.copyWith(
          roomState: RoomState.ready,
          clearCleaning: true,
          cleanliness: 100,
          suppliesStocked: true,
        );
        for (final t in b.tasks.values.toList()) {
          if (t.roomId == r.roomId &&
              (t.taskType == TaskType.housekeeping ||
                  t.taskType == TaskType.inspection) &&
              t.status.isOpen) {
            b.tasks[t.taskId] = t.copyWith(
              status: TaskStatus.cancelled,
              completionTime: b.tick,
            );
          }
        }
        b.emit(GameEventType.gentleReset, roomId: r.roomId);
        return true;
      }
    }
    for (final r in b.rooms.values.toList()) {
      if (r.isVacant || !usefulFor(r)) continue;
      final g = b.guests[r.assignedGuestId];
      if (g == null || g.missionId == m.missionId) continue;
      _guests.departGently(b, g.guestId);
      b.emit(GameEventType.gentleReset, roomId: r.roomId, guestId: g.guestId);
      return true;
    }
    // Rooms under maintenance from earlier: quietly fixed by the team.
    for (final r in b.rooms.values.toList()) {
      if (r.roomState == RoomState.maintenance && usefulFor(r)) {
        final issue = b.issues[r.maintenanceIssueId];
        if (issue != null) {
          b.issues[issue.issueId] = issue.copyWith(fixed: true);
          final t = b.tasks[issue.taskId];
          if (t != null && t.status.isOpen) {
            b.tasks[t.taskId] = t.copyWith(
              status: TaskStatus.cancelled,
              completionTime: b.tick,
            );
          }
        }
        b.rooms[r.roomId] = r.copyWith(
          roomState: RoomState.ready,
          clearIssue: true,
        );
        return true;
      }
    }
    return false;
  }
}

extension on GameEvent {
  /// Most events count once; nothing counts more than its own amount.
  int amountFor(Objective o) => 1;
}
