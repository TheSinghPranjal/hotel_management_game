import 'package:hotel_management_game/core/engine/enums.dart';
import 'package:hotel_management_game/core/engine/items.dart';
import 'package:hotel_management_game/features/decoration/data/decor_catalog.dart';
import 'package:hotel_management_game/features/facilities/data/chore_catalog.dart';
import 'package:hotel_management_game/features/hotel_world/domain/game_engine.dart';
import 'package:hotel_management_game/features/housekeeping/domain/housekeeping_service.dart';
import 'package:hotel_management_game/features/missions/domain/hotel_mission.dart';
import 'package:hotel_management_game/features/restaurant/domain/restaurant_service.dart';
import 'package:hotel_management_game/features/restaurant/domain/restaurant_state.dart';
import 'package:hotel_management_game/features/rooms/domain/room_state_manager.dart';

/// A patient player that only uses public engine intents (the same ones the
/// UI calls). Used to prove every mission can be completed.
class Bot {
  Bot(this.e);
  final GameEngine e;

  /// Plays the active mission until done. Returns the steps used, or -1.
  int playActive({int maxSteps = 400}) {
    final m = e.activeMission;
    if (m == null) return 0;
    for (var i = 0; i < maxSteps; i++) {
      if (e.progress.activeMissionId != m.missionId) return i;
      if (!step(m)) {
        // Nothing useful happened: let time pass (staff, diners, requests).
        e.goodNight();
      }
    }
    return e.progress.activeMissionId == m.missionId ? -1 : maxSteps;
  }

  int _remaining(HotelMission m, int i) =>
      m.objectives[i].count - (e.progress.missionCounters['o$i'] ?? 0);

  bool step(HotelMission m) {
    // 1. Objective-specific actions.
    for (var i = 0; i < m.objectives.length; i++) {
      if (_remaining(m, i) <= 0) continue;
      if (m.sequential && i != _currentSeq(m)) continue;
      if (_objectiveAction(m.objectives[i])) return true;
    }
    // 2. General hotel work.
    return _generalWork();
  }

  int _currentSeq(HotelMission m) {
    for (var i = 0; i < m.objectives.length; i++) {
      if (_remaining(m, i) > 0) return i;
    }
    return m.objectives.length;
  }

  bool _objectiveAction(Objective o) {
    final h = e.hotel;
    switch (o.type) {
      case ObjectiveType.viewRooms:
        return e.viewRooms();
      case ObjectiveType.upgrade:
        final t = UpgradeTarget.values.firstWhere((u) => u.name == o.filter);
        return e.buyUpgrade(t);
      case ObjectiveType.hire:
        for (final s in h.staff) {
          if (!s.hired && e.hire(s.staffId)) return true;
        }
        return false;
      case ObjectiveType.assign:
        final s = h.staff.where((s) => s.hired).firstOrNull;
        if (s == null) {
          for (final x in h.staff) {
            if (e.hire(x.staffId)) return true;
          }
          return false;
        }
        return e.assignStaff(s.staffId, s.role.homeDepartment);
      case ObjectiveType.decorate:
        final room = h.rooms.firstWhere((r) => r.roomState != RoomState.locked);
        return e.placeDecor(room.roomId, decorCatalog.first.id, .4, .6);
      case ObjectiveType.chore:
        return _doChore(o.filter);
      case ObjectiveType.night:
        return e.goodNight();
      case ObjectiveType.laundryFold:
        return _laundry();
      case ObjectiveType.cook:
        final dish = o.filter == null
            ? ItemType.juice
            : ItemType.values.firstWhere((x) => x.name == o.filter);
        return _cook(dish);
      case ObjectiveType.refillBuffet:
        for (final f in buffetTrays) {
          if ((h.restaurant.buffet[f] ?? 0) < 3) return e.refillBuffet(f);
        }
        return false;
      case ObjectiveType.greet:
        final g = h.guests
            .where((g) => g.guestStatus == GuestStatus.waitingAtDesk)
            .firstOrNull;
        return g != null && e.greet(g.guestId);
      default:
        return false;
    }
  }

  bool _doChore(String? filter) {
    final parts = filter?.split(':');
    final facility = parts == null
        ? FacilityId.values.firstWhere(
            (f) =>
                e.hotel.facilityUnlocked(f) &&
                choresFor(f).isNotEmpty &&
                f != FacilityId.laundry,
          )
        : FacilityId.values.firstWhere((f) => f.name == parts[0]);
    final active = e.hotel.facilities[facility]?.activeChore;
    final choreId =
        active?.choreId ??
        (parts != null && parts.length > 1
            ? parts[1]
            : choresFor(facility).first.id);
    if (active == null || active.choreId != choreId) {
      if (!e.startChore(facility, choreId)) return false;
    }
    final def = choreById(choreId)!;
    final done = e.hotel.facilities[facility]!.activeChore!.doneTargets;
    for (var i = 0; i < def.targets.length; i++) {
      if (!done.contains(i)) {
        return e.applyChore(facility, i, item: def.targets[i].item);
      }
    }
    return false;
  }

  bool _laundry() {
    final l = e.hotel.laundry;
    switch (l.stage) {
      case LaundryStage.washing:
        return e.finishWash();
      case LaundryStage.washed:
        return e.startDry();
      case LaundryStage.drying:
        return e.finishDry();
      case LaundryStage.dried:
        return e.fold(l.batchTowels > 0 ? ItemType.towel : ItemType.sheet);
      case LaundryStage.idle:
        if (l.foldedTowels > 0) return e.shelve(ItemType.towel, ItemType.towel);
        if (l.foldedSheets > 0) return e.shelve(ItemType.sheet, ItemType.sheet);
        if (l.dirtyTowels > 0) {
          return e.sortLaundry(ItemType.dirtyTowel, ItemType.towel);
        }
        if (l.dirtySheets > 0) {
          return e.sortLaundry(ItemType.dirtySheet, ItemType.sheet);
        }
        if (l.hasSorted) return e.startWash();
        return false;
    }
  }

  bool _cook(ItemType dish) {
    final c = e.hotel.restaurant.cooking;
    if (c == null || c.dish != dish) {
      if (!e.startCooking(dish)) return false;
    }
    final cur = e.hotel.restaurant.cooking!;
    return e.cookStep(recipes[dish]![cur.stepIndex].item);
  }

  bool _generalWork() {
    final h = e.hotel;
    // Reception: arrivals
    for (final g in h.guests) {
      switch (g.guestStatus) {
        case GuestStatus.waitingAtDesk:
          if (e.greet(g.guestId)) return true;
        case GuestStatus.checkingIn:
          if (g.assignedRoomId == null) {
            final room = _bestRoom(g.guestId);
            if (room != null && e.assignRoom(g.guestId, room)) return true;
          } else if (e.giveKey(g.guestId, g.assignedRoomId!)) {
            return true;
          }
        case GuestStatus.keyReceived:
          if (!g.guided && e.guide(g.guestId)) return true;
        case GuestStatus.waitingCheckout:
          if (e.takeKeyBack(g.guestId)) return true;
        case GuestStatus.checkingOut:
          if (e.sayGoodbye(g.guestId)) return true;
        default:
          break;
      }
    }
    // Luggage
    for (final l in GameEngine.luggage.waitingBags(h)) {
      if (e.loadLuggage(l.luggageId)) return true;
    }
    if (h.luggageTrolley.isNotEmpty) {
      final dest = h.bag(h.luggageTrolley.first)!.destinationRoomId!;
      if (e.deliverLuggage(dest)) return true;
    }
    // Room service
    for (final t in h.openTasks.where(
      (t) => t.taskType == TaskType.roomService,
    )) {
      final guest = h.guest(t.guestId);
      if (guest == null || guest.guestStatus != GuestStatus.inRoom) continue;
      for (final need in t.requiredItems.entries) {
        final have = h.serviceTrolley[need.key] ?? 0;
        if (have < need.value) {
          if (e.loadItem(need.key)) return true;
          if (itemSource(need.key) == ItemSource.kitchen) {
            return _cook(need.key);
          }
          if (need.key == ItemType.towel || need.key == ItemType.soap) {
            return _restock();
          }
        }
      }
      if (e.deliverRoomService(guest.assignedRoomId!)) return true;
    }
    // Restaurant
    for (final t in h.restaurant.tables) {
      if (t.phase == TablePhase.waiting) {
        if (e.serve(t.index, t.order!)) return true;
        if (recipes.containsKey(t.order) && _cook(t.order!)) return true;
      }
      if (t.phase == TablePhase.eating && e.finishMeal(t.index)) return true;
      if (t.phase == TablePhase.dirty && e.clearTable(t.index)) return true;
    }
    if (h.restaurant.dirtyDishes > 0 && e.washDish()) return true;
    // Housekeeping
    for (final r in h.rooms) {
      if (r.roomState == RoomState.inspection ||
          r.roomState == RoomState.available) {
        if (e.inspect(r.roomId)) return true;
      }
      if (r.roomState == RoomState.needsCleaning ||
          r.roomState == RoomState.cleaning) {
        for (final a in CleaningAction.values) {
          if (a == CleaningAction.placeWelcomeGift) continue;
          if (e.clean(r.roomId, a)) return true;
          if (e.lastHint != null && e.lastHint != Hint.alreadyDone) {
            return _restock();
          }
        }
      }
    }
    // Maintenance
    for (final i in h.issues) {
      final steps = issueSteps[i.kind]!;
      for (var k = 0; k < steps.length; k++) {
        if (!i.doneTargets.contains(k) &&
            e.applyFix(i.issueId, k, item: steps[k].item)) {
          return true;
        }
      }
    }
    return false;
  }

  bool _restock() {
    if (_laundry()) return true;
    if (e.hotel.facilityUnlocked(FacilityId.laundry)) {
      return _doChore('laundry:restock_supplies');
    }
    return false;
  }

  String? _bestRoom(String guestId) {
    final g = e.hotel.guest(guestId)!;
    final res = e.hotel.reservation(g.reservationId)!;
    return const RoomAvailabilityValidator()
        .bestRoom(e.hotel.rooms, res)
        ?.roomId;
  }
}
