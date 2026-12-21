import 'enums.dart';

/// Something that happened in the hotel. Missions, rewards and audio listen
/// to events; they never inspect widgets.
class GameEvent {
  const GameEvent(
    this.type, {
    this.tags = const [],
    this.guestId,
    this.roomId,
    this.amount = 1,
    this.byStaff = false,
  });

  final GameEventType type;

  /// Filter tags such as `family`, `standard`, `pool`, `pool:pool_towels`,
  /// `juice`, `leakyTap`. Mission objective filters match against these.
  final List<String> tags;
  final String? guestId;
  final String? roomId;
  final int amount;
  final bool byStaff;

  GameEvent asStaff() => GameEvent(
    type,
    tags: tags,
    guestId: guestId,
    roomId: roomId,
    amount: amount,
    byStaff: true,
  );

  @override
  String toString() => 'GameEvent(${type.name} $tags x$amount)';
}
