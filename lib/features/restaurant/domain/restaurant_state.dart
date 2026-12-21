import '../../../core/engine/enums.dart';
import '../../../core/utilities/json.dart';

class TableState {
  const TableState({
    required this.index,
    this.guestId,
    this.order,
    this.phase = TablePhase.empty,
    this.taskId,
  });

  final int index;
  final String? guestId;
  final ItemType? order;
  final TablePhase phase;
  final String? taskId;

  TableState copyWith({
    String? guestId,
    ItemType? order,
    TablePhase? phase,
    String? taskId,
    bool clear = false,
  }) => clear
      ? TableState(index: index, phase: phase ?? TablePhase.empty)
      : TableState(
          index: index,
          guestId: guestId ?? this.guestId,
          order: order ?? this.order,
          phase: phase ?? this.phase,
          taskId: taskId ?? this.taskId,
        );

  Map<String, dynamic> toJson() => {
    'index': index,
    'guestId': guestId,
    'order': order?.name,
    'phase': phase.name,
    'taskId': taskId,
  };

  factory TableState.fromJson(Map<String, dynamic> j) => TableState(
    index: intOf(j['index']),
    guestId: strOrNull(j['guestId']),
    order: enumByNameOrNull(ItemType.values, j['order']),
    phase: enumByName(TablePhase.values, j['phase'], TablePhase.empty),
    taskId: strOrNull(j['taskId']),
  );
}

class CookingSession {
  const CookingSession({required this.dish, this.stepIndex = 0});
  final ItemType dish;
  final int stepIndex;

  Map<String, dynamic> toJson() => {'dish': dish.name, 'stepIndex': stepIndex};
  factory CookingSession.fromJson(Map<String, dynamic> j) => CookingSession(
    dish: enumByName(ItemType.values, j['dish'], ItemType.juice),
    stepIndex: intOf(j['stepIndex']),
  );
}

const List<ItemType> buffetTrays = [
  ItemType.bread,
  ItemType.fruit,
  ItemType.cereal,
  ItemType.cookies,
];

class RestaurantState {
  const RestaurantState({
    required this.tables,
    required this.buffet,
    this.prepared = const {},
    this.dirtyDishes = 0,
    this.cooking,
  });

  factory RestaurantState.initial() => RestaurantState(
    tables: List.generate(4, (i) => TableState(index: i)),
    buffet: {for (final t in buffetTrays) t: 3},
  );

  final List<TableState> tables;

  /// Buffet tray level 0..3 per food.
  final Map<ItemType, int> buffet;

  /// Cooked dishes waiting at the kitchen pass.
  final Map<ItemType, int> prepared;
  final int dirtyDishes;
  final CookingSession? cooking;

  RestaurantState copyWith({
    List<TableState>? tables,
    Map<ItemType, int>? buffet,
    Map<ItemType, int>? prepared,
    int? dirtyDishes,
    CookingSession? cooking,
    bool clearCooking = false,
  }) => RestaurantState(
    tables: tables ?? this.tables,
    buffet: buffet ?? this.buffet,
    prepared: prepared ?? this.prepared,
    dirtyDishes: dirtyDishes ?? this.dirtyDishes,
    cooking: clearCooking ? null : (cooking ?? this.cooking),
  );

  Map<String, dynamic> toJson() => {
    'tables': tables.map((e) => e.toJson()).toList(),
    'buffet': itemMapToJson(buffet),
    'prepared': itemMapToJson(prepared),
    'dirtyDishes': dirtyDishes,
    'cooking': cooking?.toJson(),
  };

  factory RestaurantState.fromJson(Map<String, dynamic> j) {
    final tables = mapList(j['tables']).map(TableState.fromJson).toList();
    return RestaurantState(
      tables: tables.isEmpty ? RestaurantState.initial().tables : tables,
      buffet: itemMapFromJson(j['buffet']),
      prepared: itemMapFromJson(j['prepared']),
      dirtyDishes: intOf(j['dirtyDishes']),
      cooking: j['cooking'] is Map
          ? CookingSession.fromJson(mapOf(j['cooking']))
          : null,
    );
  }
}
