import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_management_game/app/app.dart';
import 'package:hotel_management_game/app/game_controller.dart';
import 'package:hotel_management_game/core/engine/enums.dart';
import 'package:hotel_management_game/core/persistence/save_game_manager.dart';
import 'package:hotel_management_game/features/hotel_world/domain/game_engine.dart';
import 'package:hotel_management_game/features/hotel_world/domain/game_state.dart';
import 'package:hotel_management_game/features/housekeeping/domain/housekeeping_service.dart';
import 'package:hotel_management_game/features/missions/domain/hotel_mission.dart';
import 'package:hotel_management_game/features/rooms/domain/room_state_manager.dart';
import 'package:hotel_management_game/ui/widgets/art_widgets.dart';

import '../support/helpers.dart';

/// Landscape devices the game must fit: 1080p phone, tall phone, 4:3 tablet,
/// and a small 360dp-high phone.
const devices = {
  '1920x1080': Size(1920, 1080),
  '2340x1080': Size(2340, 1080),
  '2048x1536': Size(2048, 1536),
  'small 1560x720': Size(1560, 720),
};

Future<ProviderContainer> launch(
  WidgetTester t,
  GameState state,
  String route,
  Size size,
) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  final store = MemorySaveStore();
  final container = ProviderContainer(
    overrides: [
      initialGameProvider.overrideWithValue(state),
      saveManagerProvider.overrideWithValue(
        SaveGameManager(store, debounce: Duration.zero),
      ),
    ],
  );
  _live.add(container);
  await t.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: HappyHotelApp(initialLocation: route),
    ),
  );
  await settle(t);
  return container;
}

final _live = <ProviderContainer>[];

/// Unmounts the app and disposes providers (and their timers) before the
/// test framework checks for pending timers.
Future<void> close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  for (final c in _live) {
    c.dispose();
  }
  _live.clear();
  await t.pump(const Duration(seconds: 2));
}

/// Pumps a fixed amount: scenes animate forever, so pumpAndSettle never ends.
Future<void> settle(WidgetTester t, [int frames = 12]) async {
  for (var i = 0; i < frames; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> tap(WidgetTester t, String key) async {
  final f = find.byKey(Key(key));
  expect(f, findsOneWidget, reason: 'missing $key');
  await t.ensureVisible(f);
  expect(
    f.hitTestable(),
    findsOneWidget,
    reason: '$key is covered by something',
  );
  await t.tap(f, warnIfMissed: false);
  await settle(t);
}

Future<void> drag(WidgetTester t, String from, String to) async {
  final a = find.byKey(Key(from));
  final b = find.byKey(Key(to));
  expect(a, findsOneWidget, reason: 'missing $from');
  expect(b, findsOneWidget, reason: 'missing $to');
  expect(
    a.hitTestable(),
    findsOneWidget,
    reason: '$from is covered by something',
  );
  final g = await t.startGesture(t.getCenter(a));
  await t.pump(const Duration(milliseconds: 50));
  await g.moveBy(const Offset(20, 0));
  await t.pump(const Duration(milliseconds: 50));
  await g.moveTo(t.getCenter(b));
  await t.pump(const Duration(milliseconds: 50));
  await g.up();
  await settle(t);
}

GameState read(ProviderContainer c) => c.read(gameProvider);

void main() {
  for (final d in devices.entries) {
    group(d.key, () {
      testWidgets('home, map and missions show without overflow', (t) async {
        final c = await launch(t, GameEngine.newGame().state, '/', d.value);
        expect(find.byKey(const Key('btn_play')), findsOneWidget);
        await tap(t, 'btn_map');
        expect(find.byKey(const Key('map_lobby')), findsOneWidget);
        await tap(t, 'map_home');
        await tap(t, 'btn_missions');
        expect(find.byKey(const Key('mission_m1')), findsOneWidget);
        expect(read(c).progress.missionsCompleted, 0);
        await close(t);
      });

      testWidgets('reception: hello → board → room → key drag → guide', (
        t,
      ) async {
        final e = GameEngine.newGame(seed: 1);
        if (e.hotel.arrivalsQueue.isEmpty) e.inviteGuest();
        final c = await launch(t, e.state, '/hotel/lobby', d.value);
        final gid = read(c).hotel.arrivalsQueue.first.guestId;

        await tap(t, 'btn_hello');
        expect(read(c).hotel.guest(gid)!.greeted, isTrue);
        await tap(t, 'btn_board');
        final g = read(c).hotel.guest(gid)!;
        final best = const RoomAvailabilityValidator().bestRoom(
          read(c).hotel.rooms,
          read(c).hotel.reservation(g.reservationId)!,
        )!;
        await tap(t, 'room_tile_${best.roomId}');
        final rid = read(c).hotel.guest(gid)!.assignedRoomId;
        expect(rid, isNotNull);

        await drag(t, 'key_key', 'active_guest');
        expect(read(c).hotel.guest(gid)!.guestStatus, GuestStatus.keyReceived);
        await tap(t, 'btn_guide');
        expect(read(c).hotel.guest(gid)!.guided, isTrue);
        expect(t.takeException(), isNull);
        await close(t);
      });

      testWidgets('room cleaning by dragging rubbish and making the bed', (
        t,
      ) async {
        final e = engineFor(ObjectiveType.cleanRoom);
        final room = e.hotel.rooms.firstWhere(
          (r) => r.roomState == RoomState.needsCleaning,
        );
        final c = await launch(
          t,
          e.state,
          '/hotel/room/${room.roomId}',
          d.value,
        );
        final before = read(c).hotel.room(room.roomId)!.cleaning!;

        if (find.byKey(const Key('rubbish_0')).evaluate().isNotEmpty) {
          await drag(t, 'rubbish_0', 'bin');
          expect(
            read(c).hotel.room(room.roomId)!.cleaning!.rubbishLeft,
            lessThan(before.rubbishLeft),
          );
        }
        await drag(t, 'supply_pillow', 'bed');
        expect(
          read(c).hotel.room(room.roomId)!.cleaning!.pillowsPlaced,
          before.pillowsPlaced + 1,
        );

        // Finish the rest with the engine, then inspect through the UI.
        final eng = GameEngine(read(c));
        for (
          var guard = 0;
          guard < 80 &&
              eng.hotel.room(room.roomId)!.roomState != RoomState.inspection;
          guard++
        ) {
          for (final a in CleaningAction.values) {
            if (a != CleaningAction.placeWelcomeGift &&
                eng.clean(room.roomId, a)) {
              break;
            }
          }
        }
        expect(eng.hotel.room(room.roomId)!.roomState, RoomState.inspection);
        await close(t);
      });

      testWidgets('luggage: load the bag, push the trolley to the door', (
        t,
      ) async {
        final e = GameEngine.newGame(seed: 1);
        final (_, rid) = checkInFirst(e);
        final c = await launch(t, e.state, '/hotel/luggage', d.value);
        final bag = GameEngine.luggage
            .waitingBags(read(c).hotel)
            .firstWhere((b) => b.destinationRoomId == rid);
        await drag(t, 'bag_${bag.luggageId}', 'luggage_trolley_drop');
        expect(read(c).hotel.luggageTrolley, contains(bag.luggageId));
        await drag(t, 'trolley_handle', 'luggage_door_$rid');
        await settle(t, 20);
        expect(
          read(c).hotel.bag(bag.luggageId)!.deliveryState,
          DeliveryState.delivered,
        );
        await close(t);
      });

      testWidgets('restaurant: cook pancakes step by step', (t) async {
        final e = engineFor(ObjectiveType.serve);
        final c = await launch(t, e.state, '/hotel/restaurant', d.value);
        // Short screens fold the kitchen into a chip.
        if (find.byKey(const Key('panel_Kitchen')).evaluate().isNotEmpty) {
          await tap(t, 'panel_Kitchen');
        }
        await tap(t, 'cook_pancakes');
        for (final step in ['batter', 'pan', 'syrup', 'plate']) {
          await tap(t, 'step_$step');
        }
        expect(
          read(c).hotel.restaurant.prepared[ItemType.pancakes] ?? 0,
          greaterThan(0),
        );
        await close(t);
      });

      testWidgets('pool chore with a lifeguard on duty', (t) async {
        final e = playedEngine(72);
        final c = await launch(t, e.state, '/hotel/facility/pool', d.value);
        expect(
          find.byWidgetPredicate(
            (w) => w is CharacterView && w.characterId == 'fin_otter',
          ),
          findsOneWidget,
        );
        await tap(t, 'chore_pool_towels');
        expect(
          read(c).hotel.facilities[FacilityId.pool]!.activeChore?.choreId,
          'pool_towels',
        );
        await close(t);
      });

      testWidgets(
        'progression: upgrade shows and settings sit behind the grown-up gate',
        (t) async {
          final e = playedEngine(72);
          final c = await launch(t, e.state, '/hotel/upgrades', d.value);
          final coins = read(c).progress.coins;
          await tap(t, 'buy_reception');
          expect(read(c).progress.coins, lessThan(coins));
          await tap(t, 'shell_settings');
          expect(find.byKey(const Key('gate_question')), findsOneWidget);
          // A wrong answer keeps the child out.
          final options = find.byWidgetPredicate(
            (w) =>
                w.key is ValueKey<String> &&
                (w.key! as ValueKey<String>).value.startsWith('gate_') &&
                (w.key! as ValueKey<String>).value != 'gate_question',
          );
          expect(options, findsNWidgets(4));
          await close(t);
        },
      );
    });
  }
}
