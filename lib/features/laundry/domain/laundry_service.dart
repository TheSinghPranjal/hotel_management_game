import '../../../core/engine/enums.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../../tasks/domain/hotel_task_manager.dart';

/// Dirty bag → sorting baskets → washer → dryer → folding → shelves.
class LaundryService {
  const LaundryService();

  static const _tasks = HotelTaskManager();
  static const int machineCapacity = 8;

  void _touchTask(HotelBuilder b) {
    final l = b.laundry;
    final work =
        l.dirtyTowels +
        l.dirtySheets +
        l.sortedTowels +
        l.sortedSheets +
        l.batchTowels +
        l.batchSheets +
        l.foldedTowels +
        l.foldedSheets;
    final t = _tasks.openTaskForB(b, type: TaskType.laundry);
    if (work == 0) {
      _tasks.complete(b, t?.taskId);
    } else if (t == null) {
      _tasks.create(
        b,
        type: TaskType.laundry,
        department: Department.laundry,
        status: TaskStatus.inProgress,
      );
    }
  }

  /// Drag one dirty item from the bag into its basket.
  ActionResult sort(HotelState s, ItemType item, ItemType basket) {
    final b = HotelBuilder(s);
    final l = b.laundry;
    if (item != ItemType.dirtyTowel && item != ItemType.dirtySheet) {
      return b.fail(Hint.wrongItem);
    }
    final want = item == ItemType.dirtyTowel ? ItemType.towel : ItemType.sheet;
    if (basket != want) return b.fail(Hint.wrongItem);
    if (item == ItemType.dirtyTowel) {
      if (l.dirtyTowels <= 0) return b.fail(Hint.nothingToDo);
      b.laundry = l.copyWith(
        dirtyTowels: l.dirtyTowels - 1,
        sortedTowels: l.sortedTowels + 1,
      );
    } else {
      if (l.dirtySheets <= 0) return b.fail(Hint.nothingToDo);
      b.laundry = l.copyWith(
        dirtySheets: l.dirtySheets - 1,
        sortedSheets: l.sortedSheets + 1,
      );
    }
    _touchTask(b);
    b.emit(GameEventType.laundrySorted, tags: [want.name]);
    return b.ok();
  }

  ActionResult startWash(HotelState s) {
    final b = HotelBuilder(s);
    final l = b.laundry;
    if (l.stage != LaundryStage.idle) return b.fail(Hint.notReadyYet);
    if (!l.hasSorted) return b.fail(Hint.nothingToDo);
    final towels = l.sortedTowels.clamp(0, machineCapacity);
    final sheets = l.sortedSheets.clamp(0, machineCapacity - towels);
    b.laundry = l.copyWith(
      stage: LaundryStage.washing,
      sortedTowels: l.sortedTowels - towels,
      sortedSheets: l.sortedSheets - sheets,
      batchTowels: towels,
      batchSheets: sheets,
    );
    b.emit(GameEventType.washStarted);
    return b.ok();
  }

  ActionResult finishWash(HotelState s) {
    final b = HotelBuilder(s);
    if (b.laundry.stage != LaundryStage.washing) {
      return b.fail(Hint.notReadyYet);
    }
    b.laundry = b.laundry.copyWith(stage: LaundryStage.washed);
    b.emit(GameEventType.washDone);
    return b.ok();
  }

  ActionResult startDry(HotelState s) {
    final b = HotelBuilder(s);
    if (b.laundry.stage != LaundryStage.washed) return b.fail(Hint.notReadyYet);
    b.laundry = b.laundry.copyWith(stage: LaundryStage.drying);
    return b.ok();
  }

  ActionResult finishDry(HotelState s) {
    final b = HotelBuilder(s);
    if (b.laundry.stage != LaundryStage.drying) return b.fail(Hint.notReadyYet);
    b.laundry = b.laundry.copyWith(stage: LaundryStage.dried);
    b.emit(GameEventType.dryDone);
    return b.ok();
  }

  /// Tap a warm towel/sheet on the folding table to fold it.
  ActionResult fold(HotelState s, ItemType item) {
    final b = HotelBuilder(s);
    final l = b.laundry;
    if (l.stage != LaundryStage.dried) return b.fail(Hint.notReadyYet);
    if (item == ItemType.towel && l.batchTowels > 0) {
      b.laundry = l.copyWith(
        batchTowels: l.batchTowels - 1,
        foldedTowels: l.foldedTowels + 1,
      );
    } else if (item == ItemType.sheet && l.batchSheets > 0) {
      b.laundry = l.copyWith(
        batchSheets: l.batchSheets - 1,
        foldedSheets: l.foldedSheets + 1,
      );
    } else {
      return b.fail(Hint.nothingToDo);
    }
    if (b.laundry.batchTowels + b.laundry.batchSheets == 0) {
      b.laundry = b.laundry.copyWith(stage: LaundryStage.idle);
    }
    b.emit(GameEventType.laundryFolded, tags: [item.name]);
    return b.ok();
  }

  /// Drag folded linen onto the right shelf → clean inventory.
  ActionResult shelve(HotelState s, ItemType item, ItemType shelf) {
    final b = HotelBuilder(s);
    final l = b.laundry;
    if (item != shelf) return b.fail(Hint.wrongItem);
    if (item == ItemType.towel && l.foldedTowels > 0) {
      b.laundry = l.copyWith(foldedTowels: l.foldedTowels - 1);
    } else if (item == ItemType.sheet && l.foldedSheets > 0) {
      b.laundry = l.copyWith(foldedSheets: l.foldedSheets - 1);
    } else {
      return b.fail(Hint.nothingToDo);
    }
    b.addStock(item, 1);
    _touchTask(b);
    b.emit(GameEventType.laundryShelved, tags: [item.name]);
    return b.ok();
  }

  /// Adds dirty laundry (mission seeds).
  void addDirty(HotelBuilder b, {int towels = 0, int sheets = 0}) {
    b.laundry = b.laundry.copyWith(
      dirtyTowels: b.laundry.dirtyTowels + towels,
      dirtySheets: b.laundry.dirtySheets + sheets,
    );
    _touchTask(b);
  }
}
