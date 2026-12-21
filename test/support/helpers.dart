import 'package:hotel_management_game/core/engine/enums.dart';
import 'package:hotel_management_game/features/hotel_world/domain/game_engine.dart';
import 'package:hotel_management_game/features/missions/data/mission_catalog.dart';
import 'package:hotel_management_game/features/rooms/domain/room_state_manager.dart';

import 'package:hotel_management_game/features/missions/domain/hotel_mission.dart';

import 'bot.dart';

/// An engine that has played the first [missions] campaign missions.
GameEngine playedEngine(int missions, {int seed = 3}) {
  final e = GameEngine.newGame(seed: seed);
  final bot = Bot(e);
  for (final m in campaignMissions.take(missions)) {
    e.startMission(m.missionId);
    bot.playActive();
  }
  return e;
}

/// Greets the first waiting guest and returns (guestId, best roomId).
(String, String) greetFirst(GameEngine e) {
  if (e.hotel.arrivalsQueue.isEmpty) e.inviteGuest();
  final g = e.hotel.arrivalsQueue.first;
  e.greet(g.guestId);
  final res = e.hotel.reservation(g.reservationId)!;
  final room = const RoomAvailabilityValidator().bestRoom(e.hotel.rooms, res)!;
  return (g.guestId, room.roomId);
}

/// Fully checks in the first waiting guest; returns (guestId, roomId).
(String, String) checkInFirst(GameEngine e) {
  final (gid, rid) = greetFirst(e);
  e.assignRoom(gid, rid);
  e.giveKey(gid, rid);
  e.guide(gid);
  return (gid, rid);
}

GuestStatus statusOf(GameEngine e, String gid) =>
    e.hotel.guest(gid)!.guestStatus;

/// Plays up to the first campaign mission that uses [t], then starts it so
/// its seeds (messy rooms, laundry, issues, diners…) are on the board.
GameEngine engineFor(ObjectiveType t, {int seed = 3}) {
  final i = campaignMissions.indexWhere(
    (m) => m.objectives.any((o) => o.type == t),
  );
  final e = playedEngine(i, seed: seed);
  e.startMission(campaignMissions[i].missionId);
  return e;
}
