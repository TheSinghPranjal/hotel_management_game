import '../../../core/engine/enums.dart';
import '../../../core/engine/items.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../../tasks/domain/hotel_task_manager.dart';

/// Guest requests → service trolley → delivery to the right room.
class RoomServiceManager {
  const RoomServiceManager();

  static const int trolleyCapacity = 6;
  static const _tasks = HotelTaskManager();

  /// Creates one request (possibly with several items) for a staying guest.
  String? createRequest(
    HotelBuilder b,
    String guestId,
    Map<ItemType, int> items,
  ) {
    final g = b.guests[guestId];
    if (g == null || items.isEmpty) return null;
    final food = items.keys.any((i) => itemSource(i) == ItemSource.kitchen);
    final id = _tasks.create(
      b,
      type: TaskType.roomService,
      department: food ? Department.kitchen : Department.housekeeping,
      guestId: guestId,
      roomId: g.assignedRoomId,
      requiredItems: Map.unmodifiable(items),
    );
    b.guests[guestId] = g.copyWith(serviceRequests: [...g.serviceRequests, id]);
    b.emit(
      GameEventType.requestCreated,
      guestId: guestId,
      roomId: g.assignedRoomId,
      tags: items.keys.map((e) => e.name).toList(),
    );
    return id;
  }

  int trolleyCount(Map<ItemType, int> trolley) =>
      trolley.values.fold(0, (a, b) => a + b);

  /// How many of [item] can be picked right now.
  int available(HotelState s, ItemType item) {
    switch (itemSource(item)) {
      case ItemSource.pantry:
        return 99;
      case ItemSource.linen:
        return s.stock(item);
      case ItemSource.kitchen:
        return s.restaurant.prepared[item] ?? 0;
      case ItemSource.other:
        return 0;
    }
  }

  ActionResult loadItem(HotelState s, ItemType item) {
    final b = HotelBuilder(s);
    if (trolleyCount(b.serviceTrolley) >= trolleyCapacity) {
      return b.fail(Hint.trolleyFull);
    }
    switch (itemSource(item)) {
      case ItemSource.pantry:
        break;
      case ItemSource.linen:
        if (b.stock(item) <= 0) {
          return b.fail(
            item == ItemType.towel ? Hint.needTowels : Hint.needSoap,
          );
        }
        b.addStock(item, -1);
      case ItemSource.kitchen:
        final have = b.restaurant.prepared[item] ?? 0;
        if (have <= 0) return b.fail(Hint.needDish);
        final p = Map.of(b.restaurant.prepared);
        if (have == 1) {
          p.remove(item);
        } else {
          p[item] = have - 1;
        }
        b.restaurant = b.restaurant.copyWith(prepared: p);
      case ItemSource.other:
        return b.fail(Hint.wrongItem);
    }
    b.serviceTrolley[item] = (b.serviceTrolley[item] ?? 0) + 1;
    _refreshReadiness(b);
    b.emit(GameEventType.itemLoaded, tags: [item.name]);
    return b.ok();
  }

  ActionResult unloadItem(HotelState s, ItemType item) {
    final b = HotelBuilder(s);
    final have = b.serviceTrolley[item] ?? 0;
    if (have <= 0) return b.fail(Hint.trolleyEmpty);
    if (have == 1) {
      b.serviceTrolley.remove(item);
    } else {
      b.serviceTrolley[item] = have - 1;
    }
    switch (itemSource(item)) {
      case ItemSource.linen:
        b.addStock(item, 1);
      case ItemSource.kitchen:
        final p = Map.of(b.restaurant.prepared);
        p[item] = (p[item] ?? 0) + 1;
        b.restaurant = b.restaurant.copyWith(prepared: p);
      default:
        break;
    }
    _refreshReadiness(b);
    return b.ok();
  }

  bool _covers(Map<ItemType, int> trolley, Map<ItemType, int> need) =>
      need.entries.every((e) => (trolley[e.key] ?? 0) >= e.value);

  void _refreshReadiness(HotelBuilder b) {
    for (final t in b.tasks.values.toList()) {
      if (t.taskType != TaskType.roomService || !t.status.isOpen) continue;
      if (_covers(b.serviceTrolley, t.requiredItems)) {
        _tasks.markReady(b, t.taskId);
      } else if (t.status == TaskStatus.ready) {
        b.tasks[t.taskId] = t.copyWith(
          status: TaskStatus.inProgress,
          progress: .5,
        );
      }
    }
  }

  /// Delivers to [roomId]. Validates room, guest, items and quantities.
  ActionResult deliver(HotelState s, String roomId, {bool byStaff = false}) {
    final b = HotelBuilder(s);
    final room = b.rooms[roomId];
    if (room == null) return b.fail(Hint.notFound);
    final guestId = room.assignedGuestId;
    final g = b.guests[guestId];
    if (g == null || g.guestStatus != GuestStatus.inRoom) {
      return b.fail(Hint.wrongRoom);
    }
    final open = b.tasks.values
        .where(
          (t) =>
              t.taskType == TaskType.roomService &&
              t.guestId == g.guestId &&
              t.status.isOpen,
        )
        .toList();
    if (open.isEmpty) return b.fail(Hint.wrongRoom);
    if (b.serviceTrolley.isEmpty) return b.fail(Hint.trolleyEmpty);
    final match = open.where((t) => _covers(b.serviceTrolley, t.requiredItems));
    if (match.isEmpty) return b.fail(Hint.missingItems);
    final task = match.first;
    for (final e in task.requiredItems.entries) {
      final left = (b.serviceTrolley[e.key] ?? 0) - e.value;
      if (left <= 0) {
        b.serviceTrolley.remove(e.key);
      } else {
        b.serviceTrolley[e.key] = left;
      }
    }
    if (!_tasks.complete(b, task.taskId)) return b.fail(Hint.alreadyDone);
    b.tasks[task.taskId] = b.tasks[task.taskId]!.copyWith(
      deliveredItems: task.requiredItems,
    );
    b.guests[g.guestId] = g.copyWith(
      satisfaction: g.satisfaction + 8,
      serviceRequests: g.serviceRequests
          .where((id) => id != task.taskId)
          .toList(),
    );
    _refreshReadiness(b);
    b.emit(
      GameEventType.roomServiceDelivered,
      guestId: g.guestId,
      roomId: roomId,
      tags: task.requiredItems.keys.map((e) => e.name).toList(),
    );
    return b.ok();
  }

  /// The open request of the guest staying in [roomId], if any.
  Map<ItemType, int>? requestFor(HotelState s, String roomId) {
    final room = s.room(roomId);
    if (room?.assignedGuestId == null) return null;
    for (final t in s.tasks) {
      if (t.taskType == TaskType.roomService &&
          t.status.isOpen &&
          t.guestId == room!.assignedGuestId) {
        return t.requiredItems;
      }
    }
    return null;
  }
}
