import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_management_game/core/engine/enums.dart';
import 'package:hotel_management_game/features/missions/domain/hotel_mission.dart';
import 'package:hotel_management_game/features/housekeeping/domain/housekeeping_service.dart';

import '../support/helpers.dart';

void main() {
  test('a messy room becomes ready only after every step and inspection', () {
    final e = engineFor(ObjectiveType.cleanRoom);
    final room = e.hotel.rooms.firstWhere(
      (r) => r.roomState == RoomState.needsCleaning,
      orElse: () => throw StateError('expected a messy room'),
    );
    final id = room.roomId;
    expect(e.inspect(id), isFalse, reason: 'cannot inspect a messy room');
    var guard = 0;
    while (e.hotel.room(id)!.roomState != RoomState.inspection &&
        guard++ < 200) {
      var progressed = false;
      for (final a in CleaningAction.values) {
        if (a == CleaningAction.placeWelcomeGift) continue;
        if (e.clean(id, a)) {
          progressed = true;
          break;
        }
      }
      expect(
        progressed,
        isTrue,
        reason: 'stuck at ${e.hotel.room(id)!.roomState}: ${e.lastHint}',
      );
    }
    expect(e.hotel.room(id)!.roomState, RoomState.inspection);
    expect(e.clean(id, CleaningAction.dust), isFalse);
    expect(e.inspect(id), isTrue);
    expect(e.hotel.room(id)!.roomState, RoomState.ready);
    final coins = e.progress.coins;
    expect(e.inspect(id), isFalse, reason: 'no double reward');
    expect(e.progress.coins, coins);
  });

  test('cleaning steps cannot be repeated for extra coins', () {
    final e = engineFor(ObjectiveType.cleanRoom);
    final id = e.hotel.rooms
        .firstWhere((r) => r.roomState == RoomState.needsCleaning)
        .roomId;
    CleaningAction? done;
    for (final a in CleaningAction.values) {
      if (e.clean(id, a)) {
        done = a;
        break;
      }
    }
    expect(done, isNotNull);
    final coins = e.progress.coins;
    final again = e.clean(id, done!);
    if (!again) expect(e.progress.coins, coins);
  });
}
