import '../../../core/engine/enums.dart';
import '../../guests/data/characters.dart';
import '../../guests/domain/guest_manager.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../../tasks/domain/hotel_task_manager.dart';
import 'restaurant_state.dart';

class RecipeStep {
  const RecipeStep(this.item, this.verb);
  final ItemType item;
  final String verb;
}

/// 2–4 simple steps per dish. Each step = pick the right ingredient/tool.
const Map<ItemType, List<RecipeStep>> recipes = {
  ItemType.pancakes: [
    RecipeStep(ItemType.batter, 'Pour the batter'),
    RecipeStep(ItemType.pan, 'Cook in the pan'),
    RecipeStep(ItemType.syrup, 'Add syrup'),
    RecipeStep(ItemType.plate, 'Put on a plate'),
  ],
  ItemType.juice: [
    RecipeStep(ItemType.fruit, 'Choose fruit'),
    RecipeStep(ItemType.juicer, 'Squeeze in the juicer'),
    RecipeStep(ItemType.glass, 'Fill the glass'),
  ],
  ItemType.sandwich: [
    RecipeStep(ItemType.bread, 'Take some bread'),
    RecipeStep(ItemType.filling, 'Add the filling'),
    RecipeStep(ItemType.bread, 'Close the sandwich'),
    RecipeStep(ItemType.plate, 'Put on a plate'),
  ],
  ItemType.eggs: [
    RecipeStep(ItemType.egg, 'Crack the egg'),
    RecipeStep(ItemType.pan, 'Cook in the pan'),
    RecipeStep(ItemType.plate, 'Put on a plate'),
  ],
  ItemType.breakfastTray: [
    RecipeStep(ItemType.tray, 'Take a tray'),
    RecipeStep(ItemType.bread, 'Add toast'),
    RecipeStep(ItemType.fruit, 'Add fruit'),
    RecipeStep(ItemType.glass, 'Add a glass of juice'),
  ],
  ItemType.fruitBasket: [
    RecipeStep(ItemType.basket, 'Take a basket'),
    RecipeStep(ItemType.fruit, 'Fill with fruit'),
    RecipeStep(ItemType.bow, 'Tie a bow'),
  ],
  ItemType.bread: [
    RecipeStep(ItemType.bread, 'Take some bread'),
    RecipeStep(ItemType.toaster, 'Toast it'),
    RecipeStep(ItemType.plate, 'Put on a plate'),
  ],
  ItemType.cereal: [
    RecipeStep(ItemType.bowl, 'Take a bowl'),
    RecipeStep(ItemType.cereal, 'Pour the cereal'),
    RecipeStep(ItemType.milk, 'Add milk'),
  ],
  ItemType.tea: [
    RecipeStep(ItemType.cup, 'Take a cup'),
    RecipeStep(ItemType.kettle, 'Pour warm water'),
    RecipeStep(ItemType.teaBag, 'Add a tea bag'),
  ],
  ItemType.coffee: [
    RecipeStep(ItemType.cup, 'Take a cup'),
    RecipeStep(ItemType.coffeeMachine, 'Press the coffee machine'),
  ],
};

/// Things diners can order at a table.
const List<ItemType> menu = [
  ItemType.pancakes,
  ItemType.juice,
  ItemType.sandwich,
  ItemType.eggs,
  ItemType.bread,
  ItemType.cereal,
  ItemType.tea,
  ItemType.cookies,
  ItemType.milk,
  ItemType.fruit,
];

/// Coffee is only for grown-up characters.
bool canOrder(String characterId, ItemType dish) =>
    dish != ItemType.coffee || !characterOf(characterId).child;

class RestaurantService {
  const RestaurantService();

  static const _tasks = HotelTaskManager();
  static const _guests = GuestManager();

  /// Decoy choices next to the correct one (2 decoys, deterministic).
  List<ItemType> stepChoices(ItemType dish, int stepIndex) {
    final steps = recipes[dish]!;
    final right = steps[stepIndex].item;
    const pool = [
      ItemType.batter,
      ItemType.pan,
      ItemType.syrup,
      ItemType.plate,
      ItemType.fruit,
      ItemType.juicer,
      ItemType.glass,
      ItemType.bread,
      ItemType.filling,
      ItemType.egg,
      ItemType.tray,
      ItemType.basket,
      ItemType.bow,
      ItemType.toaster,
      ItemType.bowl,
      ItemType.cereal,
      ItemType.milk,
      ItemType.cup,
      ItemType.kettle,
      ItemType.teaBag,
    ];
    final decoys = pool.where((p) => p != right).toList();
    final a = decoys[(dish.index * 7 + stepIndex * 3) % decoys.length];
    final b = decoys[(dish.index * 5 + stepIndex * 11 + 4) % decoys.length];
    final list = {right, a, b}.toList();
    final rot = (dish.index + stepIndex) % list.length;
    return [...list.sublist(rot), ...list.sublist(0, rot)];
  }

  ActionResult startCooking(HotelState s, ItemType dish) {
    final b = HotelBuilder(s);
    if (!recipes.containsKey(dish)) return b.fail(Hint.wrongDish);
    b.restaurant = b.restaurant.copyWith(cooking: CookingSession(dish: dish));
    return b.ok();
  }

  ActionResult cookStep(HotelState s, ItemType choice) {
    final b = HotelBuilder(s);
    final c = b.restaurant.cooking;
    if (c == null) return b.fail(Hint.nothingToDo);
    final steps = recipes[c.dish]!;
    if (steps[c.stepIndex].item != choice) return b.fail(Hint.wrongStep);
    final next = c.stepIndex + 1;
    b.emit(GameEventType.cookStep, tags: [c.dish.name]);
    if (next >= steps.length) {
      final p = Map.of(b.restaurant.prepared);
      p[c.dish] = (p[c.dish] ?? 0) + 1;
      b.restaurant = b.restaurant.copyWith(prepared: p, clearCooking: true);
      b.emit(GameEventType.dishCooked, tags: [c.dish.name]);
    } else {
      b.restaurant = b.restaurant.copyWith(
        cooking: CookingSession(dish: c.dish, stepIndex: next),
      );
    }
    return b.ok();
  }

  /// Seats a diner at the first free table. Returns null if full.
  int? seatDiner(HotelBuilder b, ItemType order, {String? guestId}) {
    final tables = List.of(b.restaurant.tables);
    final free = tables.indexWhere((t) => t.phase == TablePhase.empty);
    if (free < 0) return null;
    final gid = guestId ?? _guests.spawnVisitor(b);
    final taskId = _tasks.create(
      b,
      type: TaskType.restaurantOrder,
      department: Department.restaurant,
      guestId: gid,
      requiredItems: {order: 1},
      payload: '$free',
    );
    tables[free] = TableState(
      index: free,
      guestId: gid,
      order: order,
      phase: TablePhase.waiting,
      taskId: taskId,
    );
    b.restaurant = b.restaurant.copyWith(tables: tables);
    final g = b.guests[gid];
    if (g != null && g.guestType != GuestType.visitor) {
      b.guests[gid] = g.copyWith(
        visitedFacility: true,
        satisfaction: g.satisfaction + 4,
      );
    }
    return free;
  }

  /// Pantry foods are served straight from the counter; cooked dishes come
  /// from the kitchen pass.
  bool _isCounterFood(ItemType i) =>
      i == ItemType.cookies || i == ItemType.milk || i == ItemType.fruit;

  ActionResult serve(HotelState s, int tableIndex, ItemType dish) {
    final b = HotelBuilder(s);
    if (tableIndex < 0 || tableIndex >= b.restaurant.tables.length) {
      return b.fail(Hint.notFound);
    }
    final t = b.restaurant.tables[tableIndex];
    if (t.phase != TablePhase.waiting) return b.fail(Hint.tableBusy);
    if (t.order != dish) return b.fail(Hint.wrongDish);
    if (!_isCounterFood(dish)) {
      final have = b.restaurant.prepared[dish] ?? 0;
      if (have <= 0) return b.fail(Hint.needDish);
      final p = Map.of(b.restaurant.prepared);
      have == 1 ? p.remove(dish) : p[dish] = have - 1;
      b.restaurant = b.restaurant.copyWith(prepared: p);
    }
    final tables = List.of(b.restaurant.tables);
    tables[tableIndex] = t.copyWith(phase: TablePhase.eating);
    b.restaurant = b.restaurant.copyWith(tables: tables);
    _tasks.complete(b, t.taskId);
    _guests.addSatisfaction(b, t.guestId, 6);
    b.emit(GameEventType.dishServed, guestId: t.guestId, tags: [dish.name]);
    return b.ok();
  }

  ActionResult finishMeal(HotelState s, int tableIndex) {
    final b = HotelBuilder(s);
    final t = b.restaurant.tables[tableIndex];
    if (t.phase != TablePhase.eating) return b.fail(Hint.notReadyYet);
    final tables = List.of(b.restaurant.tables);
    tables[tableIndex] = TableState(index: tableIndex, phase: TablePhase.dirty);
    b.restaurant = b.restaurant.copyWith(tables: tables);
    final g = b.guests[t.guestId];
    if (g != null && g.guestType == GuestType.visitor) {
      b.guests[g.guestId] = g.copyWith(guestStatus: GuestStatus.departed);
    }
    b.emit(GameEventType.mealFinished, guestId: t.guestId);
    return b.ok();
  }

  ActionResult clearTable(HotelState s, int tableIndex) {
    final b = HotelBuilder(s);
    final t = b.restaurant.tables[tableIndex];
    if (t.phase != TablePhase.dirty) return b.fail(Hint.nothingToDo);
    final tables = List.of(b.restaurant.tables);
    tables[tableIndex] = TableState(index: tableIndex);
    b.restaurant = b.restaurant.copyWith(
      tables: tables,
      dirtyDishes: b.restaurant.dirtyDishes + 1,
    );
    b.emit(GameEventType.tableCleared);
    return b.ok();
  }

  ActionResult washDish(HotelState s) {
    final b = HotelBuilder(s);
    if (b.restaurant.dirtyDishes <= 0) return b.fail(Hint.nothingToDo);
    b.restaurant = b.restaurant.copyWith(
      dirtyDishes: b.restaurant.dirtyDishes - 1,
    );
    b.emit(GameEventType.dishWashed);
    return b.ok();
  }

  ActionResult refillBuffet(HotelState s, ItemType food) {
    final b = HotelBuilder(s);
    if (!buffetTrays.contains(food)) return b.fail(Hint.wrongItem);
    final level = b.restaurant.buffet[food] ?? 0;
    if (level >= 3) return b.fail(Hint.alreadyDone);
    final buffet = Map.of(b.restaurant.buffet)..[food] = 3;
    b.restaurant = b.restaurant.copyWith(buffet: buffet);
    b.emit(GameEventType.buffetRefilled, tags: [food.name]);
    return b.ok();
  }

  /// Morning: the buffet gets eaten a little and a couple of diners arrive.
  void morning(HotelBuilder b) {
    final buffet = {
      for (final f in buffetTrays)
        f: ((b.restaurant.buffet[f] ?? 3) - 1).clamp(0, 3),
    };
    b.restaurant = b.restaurant.copyWith(buffet: buffet);
    final staying = b.guests.values
        .where((g) => g.guestStatus == GuestStatus.inRoom)
        .toList();
    for (var i = 0; i < 2; i++) {
      final order = menu[b.rng.nextInt(menu.length)];
      final guestId =
          i < staying.length &&
              !b.restaurant.tables.any((t) => t.guestId == staying[i].guestId)
          ? staying[i].guestId
          : null;
      seatDiner(b, order, guestId: guestId);
    }
  }
}
