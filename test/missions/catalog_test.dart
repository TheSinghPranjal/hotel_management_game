import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_management_game/features/missions/data/mission_catalog.dart';
import 'package:hotel_management_game/features/missions/domain/hotel_mission.dart';
import 'package:hotel_management_game/features/progression/domain/hotel_progress.dart';

void main() {
  final all = [...campaignMissions, ...storyMissions, ...challengeMissions];

  test(
    'there are at least 100 campaign missions plus story and challenge modes',
    () {
      expect(campaignMissions.length, greaterThanOrEqualTo(100));
      expect(storyMissions, isNotEmpty);
      expect(challengeMissions, isNotEmpty);
    },
  );

  test(
    'ids are unique and every unlock reference exists and comes earlier',
    () {
      final ids = <String>{};
      for (final m in all) {
        expect(
          ids.add(m.missionId),
          isTrue,
          reason: 'duplicate ${m.missionId}',
        );
      }
      final order = {for (var i = 0; i < all.length; i++) all[i].missionId: i};
      for (final m in all) {
        final after = m.unlockAfter;
        if (after != null) {
          expect(
            order.containsKey(after),
            isTrue,
            reason: '${m.missionId} needs unknown $after',
          );
          expect(
            order[after]!,
            lessThan(order[m.missionId]!),
            reason: '${m.missionId} needs later $after',
          );
        }
        expect(
          m.requiresMissions,
          inInclusiveRange(0, campaignMissions.length),
          reason: m.missionId,
        );
      }
    },
  );

  test(
    'every mission is child-sized: 1–4 objectives, small targets, text present',
    () {
      for (final m in all) {
        expect(m.title.trim(), isNotEmpty, reason: m.missionId);
        expect(
          m.intro.trim().isNotEmpty || m.story.isNotEmpty,
          isTrue,
          reason: '${m.missionId} needs words for the child',
        );
        // Campaign and challenge missions are short; story chapters may be longer.
        expect(
          m.objectives.length,
          inInclusiveRange(1, m.kind == MissionKind.story ? 8 : 4),
          reason: m.missionId,
        );
        for (final o in m.objectives) {
          expect(
            o.count,
            inInclusiveRange(1, 8),
            reason: '${m.missionId} ${o.type}',
          );
        }
        expect(m.reward.coins, greaterThan(0), reason: m.missionId);
      }
    },
  );

  test('campaign missions only need areas already open', () {
    for (var i = 0; i < campaignMissions.length; i++) {
      final m = campaignMissions[i];
      for (final f in m.requiredFacilities) {
        expect(
          facilityUnlocks[f] ?? 0,
          lessThanOrEqualTo(i),
          reason: '${m.missionId} uses $f too early',
        );
      }
    }
  });
}
