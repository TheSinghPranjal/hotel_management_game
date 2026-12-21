import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_management_game/core/persistence/save_game_manager.dart';
import 'package:hotel_management_game/features/hotel_world/domain/game_engine.dart';
import 'package:hotel_management_game/features/hotel_world/domain/game_state.dart';

import 'package:hotel_management_game/features/missions/domain/hotel_mission.dart';

import '../support/helpers.dart';

void main() {
  test('a played hotel round-trips through JSON exactly', () {
    final e = engineFor(ObjectiveType.serve);
    final json = jsonEncode(e.state.toJson());
    final back = GameState.fromJson(jsonDecode(json) as Map<String, dynamic>);
    expect(jsonEncode(back.toJson()), json);
  });

  test('saves are restored exactly and rewards are not paid twice', () async {
    final store = MemorySaveStore();
    final mgr = SaveGameManager(store, debounce: Duration.zero);
    final e = playedEngine(25);
    await mgr.saveNow(e.state);

    final loaded = await SaveGameManager(store).load();
    expect(loaded, isNotNull);
    expect(jsonEncode(loaded!.toJson()), jsonEncode(e.state.toJson()));

    // Replaying a finished mission after reload pays nothing.
    final again = GameEngine(loaded);
    final coins = again.progress.coins;
    final done = again.progress.completedMissions.first;
    again.startMission(done);
    expect(again.progress.coins, coins);
    expect(
      again.progress.completedMissions.length,
      e.progress.completedMissions.length,
    );
  });

  test('a corrupt save is set aside and the game starts fresh', () async {
    final store = MemorySaveStore();
    await store.write('save_v1', '{not json');
    final loaded = await SaveGameManager(store).load();
    expect(loaded, isNull);
    expect(await store.read('save_corrupt'), '{not json');
  });

  test('an interrupted write falls back to the temp copy', () async {
    final store = MemorySaveStore();
    final e = playedEngine(5);
    await store.write('save_v1_tmp', jsonEncode(e.state.toJson()));
    final loaded = await SaveGameManager(store).load();
    expect(loaded?.progress.missionsCompleted, e.progress.missionsCompleted);
  });

  test('old saves without settings migrate', () {
    final e = GameEngine.newGame();
    final json = e.state.toJson()..remove('settings');
    json.remove('version');
    final migrated = SaveGameManager.migrate(json);
    expect(GameState.fromJson(migrated).settings.musicOn, isTrue);
  });

  test('debounced saves coalesce and flush writes the newest state', () async {
    final store = MemorySaveStore();
    final mgr = SaveGameManager(
      store,
      debounce: const Duration(milliseconds: 50),
    );
    final e = GameEngine.newGame();
    mgr.schedule(e.state);
    e.inviteGuest();
    mgr.schedule(e.state);
    await mgr.flush();
    final loaded = await SaveGameManager(store).load();
    expect(loaded!.hotel.guests.length, e.hotel.guests.length);
    expect(await store.read('save_v1_tmp'), isNull);
    mgr.dispose();
  });
}
