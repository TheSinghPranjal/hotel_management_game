import '../../../core/engine/enums.dart';
import '../../../core/engine/game_event.dart';
import '../../missions/domain/hotel_mission.dart';
import 'hotel_progress.dart';

class RewardGrant {
  const RewardGrant({this.coins = 0, this.stars = 0, this.reputation = 0});
  final int coins;
  final int stars;
  final int reputation;
  bool get isEmpty => coins == 0 && stars == 0 && reputation == 0;
  RewardGrant operator +(RewardGrant o) => RewardGrant(
    coins: coins + o.coins,
    stars: stars + o.stars,
    reputation: reputation + o.reputation,
  );
}

/// Turns events into coins, stars and reputation. Mission rewards are paid
/// exactly once (guarded by `rewardedMissions`).
class RewardManager {
  const RewardManager();

  RewardGrant forEvents(List<GameEvent> events) {
    var r = const RewardGrant();
    for (final e in events) {
      r =
          r +
          switch (e.type) {
            GameEventType.checkedOut => RewardGrant(
              coins: e.amount,
              stars: e.tags.contains('veryHappy') ? 1 : 0,
              reputation: e.tags.contains('veryHappy') ? 2 : 1,
            ),
            GameEventType.roomServiceDelivered => const RewardGrant(coins: 3),
            GameEventType.dishServed => const RewardGrant(coins: 2),
            GameEventType.roomCleaned => const RewardGrant(coins: 3),
            GameEventType.choreDone => const RewardGrant(
              coins: 2,
              reputation: 1,
            ),
            GameEventType.issueFixed => const RewardGrant(
              coins: 3,
              reputation: 1,
            ),
            GameEventType.luggageDelivered => const RewardGrant(coins: 1),
            _ => const RewardGrant(),
          };
    }
    return r;
  }

  /// Returns the grant and the updated progress, or `null` if already paid.
  (RewardGrant, HotelProgress)? missionReward(HotelProgress p, HotelMission m) {
    if (p.rewardedMissions.contains(m.missionId)) return null;
    final g = RewardGrant(
      coins: m.reward.coins,
      stars: m.reward.stars,
      reputation: m.reward.reputation,
    );
    return (
      g,
      apply(
        p,
        g,
      ).copyWith(rewardedMissions: {...p.rewardedMissions, m.missionId}),
    );
  }

  HotelProgress apply(HotelProgress p, RewardGrant g) => g.isEmpty
      ? p
      : p.copyWith(
          coins: p.coins + g.coins,
          stars: p.stars + g.stars,
          reputation: p.reputation + g.reputation,
          totalCoinsEarned: p.totalCoinsEarned + (g.coins > 0 ? g.coins : 0),
        );
}
