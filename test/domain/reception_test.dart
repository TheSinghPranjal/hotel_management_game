import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_management_game/core/engine/enums.dart';
import 'package:hotel_management_game/features/hotel_world/domain/game_engine.dart';
import 'package:hotel_management_game/features/hotel_world/domain/invariants.dart';
import 'package:hotel_management_game/features/missions/domain/hotel_mission.dart';
import 'package:hotel_management_game/features/rooms/domain/room_state_manager.dart';

import '../support/helpers.dart';

void main() {
  const inv = HotelStateInvariants();

  test('a guest goes desk → greeted → key → room', () {
    final e = GameEngine.newGame(seed: 1);
    final (gid, rid) = greetFirst(e);
    expect(statusOf(e, gid), GuestStatus.checkingIn);
    expect(e.giveKey(gid, rid), isFalse, reason: 'no room assigned yet');
    expect(e.lastHint, Hint.noRoomAssigned);
    expect(e.assignRoom(gid, rid), isTrue);
    expect(e.giveKey(gid, rid), isTrue);
    expect(statusOf(e, gid), GuestStatus.keyReceived);
    expect(e.hotel.room(rid)!.roomState, RoomState.occupied);
    expect(e.guide(gid), isTrue);
    expect(inv.check(e.hotel), isEmpty);
  });

  test(
    'assigning a room also counts as saying hello (forgiving for little hands)',
    () {
      final e = GameEngine.newGame(seed: 1);
      if (e.hotel.arrivalsQueue.isEmpty) e.inviteGuest();
      final g = e.hotel.arrivalsQueue.first;
      final res = e.hotel.reservation(g.reservationId)!;
      final room = const RoomAvailabilityValidator().bestRoom(
        e.hotel.rooms,
        res,
      )!;
      expect(e.assignRoom(g.guestId, room.roomId), isTrue);
      expect(e.hotel.guest(g.guestId)!.greeted, isTrue);
    },
  );

  test('cannot check in to an occupied, dirty or locked room', () {
    final e = GameEngine.newGame(seed: 2);
    final (first, firstRoom) = checkInFirst(e);
    expect(e.hotel.guest(first)!.assignedRoomId, firstRoom);
    e.inviteGuest();
    final (second, _) = greetFirst(e);
    expect(e.assignRoom(second, firstRoom), isFalse, reason: 'occupied');
    for (final r in e.hotel.rooms.where(
      (r) =>
          r.roomState == RoomState.needsCleaning ||
          r.roomState == RoomState.locked,
    )) {
      expect(
        e.assignRoom(second, r.roomId),
        isFalse,
        reason: '${r.roomId} is ${r.roomState}',
      );
    }
    expect(inv.check(e.hotel), isEmpty);
  });

  test('the same guest can never be checked in twice', () {
    final e = GameEngine.newGame(seed: 4);
    final (gid, rid) = checkInFirst(e);
    final coins = e.progress.coins;
    expect(e.giveKey(gid, rid), isFalse);
    expect(e.assignRoom(gid, rid), isFalse);
    expect(e.progress.coins, coins, reason: 'no duplicate reward');
    expect(
      e.hotel.guests.where(
        (g) => g.assignedRoomId == rid && g.guestStatus != GuestStatus.departed,
      ),
      hasLength(1),
    );
  });

  test('checkout frees the room for cleaning', () {
    final e = engineFor(ObjectiveType.checkout);
    // Run good-night until somebody wants to leave.
    String? leaving;
    for (var d = 0; d < 6 && leaving == null; d++) {
      e.goodNight();
      leaving = e.hotel.guests
          .where((g) => g.guestStatus == GuestStatus.waitingCheckout)
          .firstOrNull
          ?.guestId;
    }
    expect(leaving, isNotNull);
    final room = e.hotel.guest(leaving!)!.assignedRoomId!;
    expect(e.sayGoodbye(leaving), isFalse, reason: 'key first');
    expect(e.takeKeyBack(leaving), isTrue);
    expect(e.sayGoodbye(leaving), isTrue);
    expect(e.hotel.room(room)!.roomState, RoomState.needsCleaning);
    expect(inv.check(e.hotel), isEmpty);
  });
}
