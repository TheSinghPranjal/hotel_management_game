import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_management_game/features/hotel_world/domain/game_engine.dart';
import 'package:hotel_management_game/features/hotel_world/domain/invariants.dart';
import 'package:hotel_management_game/features/missions/data/mission_catalog.dart';

import '../support/bot.dart';

void main() {
  test('a patient player can finish all 100 campaign missions in order', () {
    final e = GameEngine.newGame(seed: 3);
    final bot = Bot(e);
    const inv = HotelStateInvariants();
    for (final m in campaignMissions) {
      expect(
        e.startMission(m.missionId),
        isTrue,
        reason: '${m.missionId} could not start: ${e.lastHint}',
      );
      final steps = bot.playActive();
      expect(
        steps,
        isNot(-1),
        reason:
            '${m.missionId} "${m.title}" got stuck. counters=${e.progress.missionCounters}',
      );
      expect(e.progress.completedMissions, contains(m.missionId));
      expect(inv.check(e.hotel), isEmpty, reason: 'after ${m.missionId}');
    }
    expect(e.progress.missionsCompleted, 100);
    expect(e.progress.unlockedProperties.length, 7);
  });

  test('story chapters and challenges can be finished once unlocked', () {
    final e = GameEngine.newGame(seed: 5);
    final bot = Bot(e);
    for (final m in campaignMissions) {
      e.startMission(m.missionId);
      bot.playActive();
    }
    for (final m in [...storyMissions, ...challengeMissions]) {
      expect(e.startMission(m.missionId), isTrue, reason: m.missionId);
      expect(
        bot.playActive(),
        isNot(-1),
        reason:
            '${m.missionId} "${m.title}" stuck: ${e.progress.missionCounters}',
      );
    }
  });
}
