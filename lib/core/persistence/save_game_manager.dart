import 'dart:async';
import 'dart:convert';

import 'package:hive_ce/hive.dart';

import '../../features/hotel_world/domain/game_state.dart';

/// Where a save lives. Hive on device, memory in tests.
abstract interface class SaveStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class MemorySaveStore implements SaveStore {
  final Map<String, String> data = {};
  @override
  Future<String?> read(String key) async => data[key];
  @override
  Future<void> write(String key, String value) async => data[key] = value;
  @override
  Future<void> delete(String key) async => data.remove(key);
}

class HiveSaveStore implements SaveStore {
  HiveSaveStore(this.box);
  final Box<String> box;

  static const boxName = 'happy_hotel';

  static Future<HiveSaveStore> open() async =>
      HiveSaveStore(await Hive.openBox<String>(boxName));

  @override
  Future<String?> read(String key) async => box.get(key);
  @override
  Future<void> write(String key, String value) async {
    await box.put(key, value);
    await box.flush();
  }

  @override
  Future<void> delete(String key) => box.delete(key);
}

/// Loads, migrates and (debounced) saves the whole [GameState].
///
/// A save is written to a temp key first and then promoted, so a crash
/// mid-write never destroys the previous good save.
class SaveGameManager {
  SaveGameManager(
    this.store, {
    this.debounce = const Duration(milliseconds: 400),
  });

  final SaveStore store;
  final Duration debounce;

  static const saveKey = 'save_v1';
  static const tempKey = 'save_v1_tmp';
  static const corruptKey = 'save_corrupt';

  Timer? _timer;
  GameState? _pending;
  Future<void> _chain = Future.value();

  /// Returns null if there is no save (or it could not be read).
  Future<GameState?> load() async {
    var raw = await store.read(saveKey);
    raw ??= await store.read(tempKey);
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final migrated = migrate(json);
      final s = GameState.fromJson(migrated);
      if (s.properties[s.activePropertyId] == null) {
        throw const FormatException('no active hotel');
      }
      return s;
    } catch (_) {
      // Keep the broken save aside for diagnostics; start fresh.
      await store.write(corruptKey, raw);
      return null;
    }
  }

  /// Upgrades older save JSON to [GameState.currentSchema].
  static Map<String, dynamic> migrate(Map<String, dynamic> json) {
    var v = (json['schemaVersion'] as num?)?.toInt() ?? 0;
    final j = Map<String, dynamic>.of(json);
    if (v < 1) {
      // v0 (pre-release) had no settings block.
      j['settings'] ??= <String, dynamic>{};
      v = 1;
    }
    j['schemaVersion'] = v;
    return j;
  }

  /// Schedules a save; repeated calls within [debounce] coalesce.
  void schedule(GameState s) {
    _pending = s;
    _timer?.cancel();
    _timer = Timer(debounce, flush);
  }

  /// Writes any pending state now (app paused / closing).
  Future<void> flush() {
    _timer?.cancel();
    _timer = null;
    final s = _pending;
    _pending = null;
    if (s == null) return _chain;
    final raw = jsonEncode(s.toJson());
    _chain = _chain.then((_) async {
      await store.write(tempKey, raw);
      await store.write(saveKey, raw);
      await store.delete(tempKey);
    });
    return _chain;
  }

  Future<void> saveNow(GameState s) {
    _pending = s;
    return flush();
  }

  Future<void> reset() async {
    _timer?.cancel();
    _pending = null;
    await store.delete(saveKey);
    await store.delete(tempKey);
  }

  void dispose() => _timer?.cancel();
}
