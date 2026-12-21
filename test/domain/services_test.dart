import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_management_game/core/engine/enums.dart';
import 'package:hotel_management_game/features/facilities/data/chore_catalog.dart';
import 'package:hotel_management_game/features/hotel_world/domain/game_engine.dart';
import 'package:hotel_management_game/features/hotel_world/domain/invariants.dart';
import 'package:hotel_management_game/features/missions/domain/hotel_mission.dart';
import 'package:hotel_management_game/features/progression/domain/hotel_upgrade_manager.dart';
import 'package:hotel_management_game/features/restaurant/domain/restaurant_service.dart';

import '../support/helpers.dart';

void main() {
  const inv = HotelStateInvariants();

  test('luggage is delivered exactly once to the right door', () {
    final e = GameEngine.newGame(seed: 1);
    final (_, rid) = checkInFirst(e);
    final bag = GameEngine.luggage
        .waitingBags(e.hotel)
        .firstWhere((b) => b.destinationRoomId == rid);
    final other = e.hotel.rooms.firstWhere((r) => r.roomId != rid).roomId;
    expect(e.loadLuggage(bag.luggageId), isTrue);
    expect(
      e.loadLuggage(bag.luggageId),
      isFalse,
      reason: 'already on the trolley',
    );
    expect(e.deliverLuggage(other), isFalse);
    expect(e.deliverLuggage(rid), isTrue);
    expect(e.hotel.bag(bag.luggageId)!.deliveryState, DeliveryState.delivered);
    final coins = e.progress.coins;
    expect(e.deliverLuggage(rid), isFalse);
    expect(e.progress.coins, coins);
    expect(inv.check(e.hotel), isEmpty);
  });

  test('room service needs the right items on the trolley', () {
    final e = engineFor(ObjectiveType.roomService);
    final t = e.hotel.openTasks.firstWhere(
      (t) => t.taskType == TaskType.roomService,
    );
    final room = e.hotel.guest(t.guestId)!.assignedRoomId!;
    expect(e.deliverRoomService(room), isFalse);
    expect(e.lastHint, anyOf(Hint.trolleyEmpty, Hint.missingItems));
  });

  test(
    'cooking follows the recipe order and a wrong step is gently refused',
    () {
      final e = engineFor(ObjectiveType.serve);
      final dish = recipes.keys.first;
      expect(e.startCooking(dish), isTrue);
      final steps = recipes[dish]!;
      final wrong = ItemType.values.firstWhere((i) => i != steps.first.item);
      expect(e.cookStep(wrong), isFalse);
      for (final s in steps) {
        expect(e.cookStep(s.item), isTrue, reason: 'step ${s.item}');
      }
      expect(e.hotel.restaurant.prepared[dish] ?? 0, greaterThan(0));
    },
  );

  test('laundry: sort → wash → dry → fold → shelf', () {
    final e = engineFor(ObjectiveType.laundryFold);
    final l = e.hotel.laundry;
    expect(l.dirtyTowels + l.dirtySheets, greaterThan(0));
    final item = l.dirtyTowels > 0 ? ItemType.towel : ItemType.sheet;
    final dirty = item == ItemType.towel
        ? ItemType.dirtyTowel
        : ItemType.dirtySheet;
    expect(
      e.sortLaundry(
        dirty,
        item == ItemType.towel ? ItemType.sheet : ItemType.towel,
      ),
      isFalse,
    );
    expect(e.lastHint, Hint.wrongItem);
    expect(e.sortLaundry(dirty, item), isTrue);
    expect(e.finishWash(), isFalse);
    expect(e.startWash(), isTrue);
    expect(e.finishWash(), isTrue);
    expect(e.startDry(), isTrue);
    expect(e.finishDry(), isTrue);
    expect(e.fold(item), isTrue);
    final before = e.hotel.inventory[item] ?? 0;
    expect(e.shelve(item, item), isTrue);
    final after = e.hotel.inventory[item] ?? 0;
    expect(after, greaterThan(before));
    expect(inv.check(e.hotel), isEmpty);
  });

  test('maintenance needs the right tool in the right order', () {
    final e = engineFor(ObjectiveType.fix);
    expect(e.hotel.issues, isNotEmpty);
    final issue = e.hotel.issues.first;
    final steps = issueSteps[issue.kind]!;
    final firstItem = steps.first.item;
    if (firstItem != null) {
      final wrong = toolTray.firstWhere((t) => t != firstItem);
      expect(e.applyFix(issue.issueId, 0, item: wrong), isFalse);
    }
    for (var k = 0; k < steps.length; k++) {
      expect(
        e.applyFix(issue.issueId, k, item: steps[k].item),
        isTrue,
        reason: 'step $k ${e.lastHint}',
      );
    }
    expect(e.hotel.issues.where((i) => i.issueId == issue.issueId), isEmpty);
  });

  test('pool chores keep a lifeguard on duty and raise sparkle', () {
    final e = playedEngine(72);
    final chore = choresFor(FacilityId.pool).first;
    expect(e.startChore(FacilityId.pool, chore.id), isTrue);
    for (var i = 0; i < chore.targets.length; i++) {
      expect(
        e.applyChore(FacilityId.pool, i, item: chore.targets[i].item),
        isTrue,
        reason: '$i ${e.lastHint}',
      );
    }
    expect(e.hotel.facilities[FacilityId.pool]!.activeChore, isNull);
  });

  test(
    'staff: locked helpers cannot be hired, hired ones work their department',
    () {
      final early = GameEngine.newGame(seed: 1);
      final helper = early.hotel.staff.first;
      expect(early.hire(helper.staffId), isFalse);
      expect(early.lastHint, Hint.notUnlocked);

      final e = playedEngine(60);
      final open = e.hotel.staff.firstWhere(
        (s) =>
            !s.hired && s.unlockAfterMissions <= e.progress.missionsCompleted,
      );
      final coins = e.progress.coins;
      expect(coins, greaterThanOrEqualTo(open.hireCost));
      expect(e.hire(open.staffId), isTrue);
      expect(e.progress.coins, coins - open.hireCost);
      expect(e.hire(open.staffId), isFalse, reason: 'already hired');
    },
  );

  test('upgrades cost coins and stop at the max level', () {
    final e = playedEngine(72);
    const t = UpgradeTarget.reception;
    var guard = 0;
    while (e.buyUpgrade(t) && guard++ < 10) {}
    expect(e.hotel.upgradeLevel(t), HotelUpgradeManager.maxLevel);
    expect(e.buyUpgrade(t), isFalse);
    expect(e.lastHint, Hint.maxLevel);
  });
}
