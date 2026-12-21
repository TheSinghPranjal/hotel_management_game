import '../../../core/engine/enums.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../../rooms/domain/entities/hotel_room.dart';
import '../../rooms/domain/room_state_manager.dart';
import '../../tasks/domain/hotel_task_manager.dart';

enum CleaningAction {
  collectRubbish,
  collectUsedTowel,
  pullBlanket,
  placePillow,
  dust,
  scrubBathroom,
  hangTowels,
  refillSoap,
  placeToiletPaper,
  placeWelcomeGift,
}

/// Turns a messy room into a ready one. Steps may be done in any order.
class HousekeepingService {
  const HousekeepingService();

  static const _rooms = RoomStateManager();
  static const _tasks = HotelTaskManager();

  static const Map<ItemType, int> restockNeeds = {
    ItemType.towel: 2,
    ItemType.sheet: 1,
    ItemType.soap: 1,
    ItemType.toiletPaper: 1,
  };

  /// A vacated room enters housekeeping with a fresh, varied mess.
  void receiveRoom(HotelBuilder b, String roomId, {bool fromCheckout = true}) {
    final room = b.rooms[roomId]!;
    if (room.roomState == RoomState.checkoutPending ||
        room.roomState == RoomState.occupied) {
      _rooms.transition(b, roomId, RoomState.needsCleaning);
    } else if (room.roomState != RoomState.needsCleaning) {
      // Mission seeds may dirty a vacant ready room.
      b.rooms[roomId] = room.copyWith(roomState: RoomState.needsCleaning);
    }
    final rng = b.rng;
    final rubbish = 2 + rng.nextInt(3);
    b.rooms[roomId] = b.rooms[roomId]!.copyWith(
      cleanliness: 20 + rng.nextInt(20),
      suppliesStocked: false,
      welcomeGift: false,
      cleaning: CleaningChecklist(
        rubbishLeft: rubbish,
        rubbishKinds: List.generate(rubbish, (_) => rng.nextInt(4)),
        dustLeft: 2 + rng.nextInt(2),
      ),
    );
    if (_tasks.openTaskForB(b, type: TaskType.housekeeping, roomId: roomId) ==
        null) {
      _tasks.create(
        b,
        type: TaskType.housekeeping,
        department: Department.housekeeping,
        roomId: roomId,
        requiredItems: const {
          ItemType.towel: 2,
          ItemType.soap: 1,
          ItemType.toiletPaper: 1,
        },
      );
    }
  }

  ActionResult act(HotelState s, String roomId, CleaningAction action) {
    final b = HotelBuilder(s);
    final room = b.rooms[roomId];
    if (room == null) return b.fail(Hint.notFound);
    final c = room.cleaning;
    if (c == null ||
        (room.roomState != RoomState.needsCleaning &&
            room.roomState != RoomState.cleaning)) {
      return b.fail(Hint.alreadyDone);
    }
    CleaningChecklist next;
    final tags = [room.roomType.name];
    switch (action) {
      case CleaningAction.collectRubbish:
        if (c.rubbishLeft <= 0) return b.fail(Hint.alreadyDone);
        next = c.copyWith(rubbishLeft: c.rubbishLeft - 1);
        b.emit(GameEventType.rubbishCollected, roomId: roomId, tags: tags);
      case CleaningAction.collectUsedTowel:
        if (c.usedTowelsLeft <= 0) return b.fail(Hint.alreadyDone);
        next = c.copyWith(usedTowelsLeft: c.usedTowelsLeft - 1);
        b.laundry = b.laundry.copyWith(dirtyTowels: b.laundry.dirtyTowels + 1);
        b.emit(GameEventType.usedTowelCollected, roomId: roomId, tags: tags);
      case CleaningAction.pullBlanket:
        if (c.blanketPulled) return b.fail(Hint.alreadyDone);
        if (b.stock(ItemType.sheet) <= 0) return b.fail(Hint.needSheets);
        b.addStock(ItemType.sheet, -1);
        b.laundry = b.laundry.copyWith(dirtySheets: b.laundry.dirtySheets + 1);
        next = c.copyWith(blanketPulled: true);
      case CleaningAction.placePillow:
        if (c.pillowsPlaced >= 2) return b.fail(Hint.alreadyDone);
        next = c.copyWith(pillowsPlaced: c.pillowsPlaced + 1);
        b.emit(GameEventType.pillowPlaced, roomId: roomId, tags: tags);
      case CleaningAction.dust:
        if (c.dustLeft <= 0) return b.fail(Hint.alreadyDone);
        next = c.copyWith(dustLeft: c.dustLeft - 1);
        b.emit(GameEventType.dusted, roomId: roomId, tags: tags);
      case CleaningAction.scrubBathroom:
        if (c.bathroomLeft <= 0) return b.fail(Hint.alreadyDone);
        next = c.copyWith(bathroomLeft: c.bathroomLeft - 1);
        if (next.bathroomLeft == 0) {
          b.emit(GameEventType.bathroomCleaned, roomId: roomId, tags: tags);
        }
      case CleaningAction.hangTowels:
        if (c.towelsHung) return b.fail(Hint.alreadyDone);
        if (b.stock(ItemType.towel) < 2) return b.fail(Hint.needTowels);
        b.addStock(ItemType.towel, -2);
        next = c.copyWith(towelsHung: true);
        b.emit(GameEventType.towelsHung, roomId: roomId, tags: tags);
      case CleaningAction.refillSoap:
        if (c.soapRefilled) return b.fail(Hint.alreadyDone);
        if (b.stock(ItemType.soap) <= 0) return b.fail(Hint.needSoap);
        b.addStock(ItemType.soap, -1);
        next = c.copyWith(soapRefilled: true);
        if (next.toiletriesDone) {
          b.emit(GameEventType.toiletriesRefilled, roomId: roomId, tags: tags);
        }
      case CleaningAction.placeToiletPaper:
        if (c.toiletPaperPlaced) return b.fail(Hint.alreadyDone);
        if (b.stock(ItemType.toiletPaper) <= 0) {
          return b.fail(Hint.needToiletPaper);
        }
        b.addStock(ItemType.toiletPaper, -1);
        next = c.copyWith(toiletPaperPlaced: true);
        if (next.toiletriesDone) {
          b.emit(GameEventType.toiletriesRefilled, roomId: roomId, tags: tags);
        }
      case CleaningAction.placeWelcomeGift:
        if (c.giftPlaced) return b.fail(Hint.alreadyDone);
        next = c.copyWith(giftPlaced: true);
        b.emit(GameEventType.giftPlaced, roomId: roomId, tags: tags);
    }
    if (!c.bedMade && next.bedMade) {
      b.emit(GameEventType.bedMade, roomId: roomId, tags: tags);
    }
    b.emit(GameEventType.cleaningAction, roomId: roomId, tags: tags);
    if (room.roomState == RoomState.needsCleaning) {
      _rooms.transition(b, roomId, RoomState.cleaning);
    }
    final cleanliness = 20 + (80 * next.doneSteps / next.totalSteps).round();
    b.rooms[roomId] = b.rooms[roomId]!.copyWith(
      cleaning: next,
      cleanliness: cleanliness,
      welcomeGift: next.giftPlaced,
      suppliesStocked: next.towelsHung && next.toiletriesDone,
    );
    final task = _tasks.openTaskForB(
      b,
      type: TaskType.housekeeping,
      roomId: roomId,
    );
    _tasks.start(b, task?.taskId);
    _tasks.progress(b, task?.taskId, next.doneSteps / next.totalSteps);
    if (next.complete) {
      _rooms.transition(b, roomId, RoomState.inspection);
      _tasks.markReady(b, task?.taskId);
    }
    return b.ok();
  }

  /// Staff shortcut: performs every remaining step if supplies allow.
  ActionResult cleanAll(HotelState s, String roomId) {
    var st = s;
    final events = [...<dynamic>[]];
    for (final a in CleaningAction.values) {
      if (a == CleaningAction.placeWelcomeGift) continue;
      while (true) {
        final r = act(st, roomId, a);
        if (!r.ok) {
          if (r.hint == Hint.alreadyDone) break;
          return ActionResult.fail(s, r.hint!);
        }
        st = r.state;
        events.addAll(r.events);
      }
    }
    return ActionResult(st, List.unmodifiable(events.cast()));
  }
}

/// Inspection → Ready. Refuses rooms whose checklist or supplies are missing.
class RoomInspectionService {
  const RoomInspectionService();

  static const _rooms = RoomStateManager();
  static const _tasks = HotelTaskManager();

  ActionResult inspect(HotelState s, String roomId) {
    final b = HotelBuilder(s);
    final room = b.rooms[roomId];
    if (room == null) return b.fail(Hint.notFound);
    if (room.roomState == RoomState.ready) return b.fail(Hint.alreadyDone);
    if (room.roomState == RoomState.available) {
      _rooms.transition(b, roomId, RoomState.ready);
      b.rooms[roomId] = b.rooms[roomId]!.copyWith(
        cleanliness: 100,
        suppliesStocked: true,
      );
      b.emit(
        GameEventType.roomInspected,
        roomId: roomId,
        tags: [room.roomType.name],
      );
      _tasks.complete(
        b,
        _tasks
            .openTaskForB(b, type: TaskType.inspection, roomId: roomId)
            ?.taskId,
      );
      return b.ok();
    }
    if (room.roomState != RoomState.inspection) return b.fail(Hint.notReadyYet);
    final c = room.cleaning;
    if (c == null || !c.complete) return b.fail(Hint.notReadyYet);
    if (!room.suppliesStocked) return b.fail(Hint.needTowels);
    _rooms.transition(b, roomId, RoomState.ready);
    b.rooms[roomId] = b.rooms[roomId]!.copyWith(
      cleanliness: 100,
      clearCleaning: true,
    );
    _tasks.complete(
      b,
      _tasks
          .openTaskForB(b, type: TaskType.housekeeping, roomId: roomId)
          ?.taskId,
    );
    b.emit(
      GameEventType.roomInspected,
      roomId: roomId,
      tags: [room.roomType.name],
    );
    b.emit(
      GameEventType.roomCleaned,
      roomId: roomId,
      tags: [room.roomType.name],
    );
    return b.ok();
  }
}
