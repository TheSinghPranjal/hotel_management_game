import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/audio/audio_manager.dart';
import '../core/engine/enums.dart';
import '../core/engine/game_event.dart';
import '../core/persistence/save_game_manager.dart';
import '../features/hotel_world/domain/game_engine.dart';
import '../features/hotel_world/domain/game_state.dart';
import '../features/missions/domain/hotel_mission.dart';
import '../features/progression/domain/reward_manager.dart';
import '../features/settings/domain/game_settings.dart';

/// Overridden in main() with the Hive-backed store; memory in tests.
final saveManagerProvider = Provider<SaveGameManager>(
  (ref) => SaveGameManager(MemorySaveStore()),
);

/// Overridden in main() with [AudioManager]; silent in tests.
final audioProvider = Provider<GameAudio>((ref) => SilentAudio());

/// The loaded save (null = new game). Overridden in main().
final initialGameProvider = Provider<GameState?>((ref) => null);

/// What just happened, for hint bubbles, reward bursts and mission cards.
class GameFeedback {
  const GameFeedback({
    required this.serial,
    this.hint,
    this.events = const [],
    this.grant = const RewardGrant(),
    this.completion,
  });
  final int serial;
  final Hint? hint;
  final List<GameEvent> events;
  final RewardGrant grant;
  final MissionCompletion? completion;

  bool get isReward => grant.coins > 0 || grant.stars > 0;
}

class FeedbackNotifier extends Notifier<GameFeedback?> {
  @override
  GameFeedback? build() => null;
  void push(GameFeedback f) => state = f;
  void clear() => state = null;
}

final feedbackProvider = NotifierProvider<FeedbackNotifier, GameFeedback?>(
  FeedbackNotifier.new,
);

/// The single source of truth. Widgets read [GameState] slices and send
/// intents through [act]; all rules live in [GameEngine].
class HotelGameController extends Notifier<GameState> {
  static const staffInterval = Duration(seconds: 12);

  late GameEngine engine;
  int _serial = 0;

  /// When the current challenge mission started (relaxed stopwatch).
  DateTime? challengeStartedAt;

  @override
  GameState build() {
    final loaded = ref.read(initialGameProvider);
    engine = loaded != null
        ? GameEngine(loaded)
        : GameEngine.newGame(
            seed: DateTime.now().millisecondsSinceEpoch % 100000,
          );
    ref.read(audioProvider).apply(engine.state.settings);
    // Hired helpers quietly do a job every little while.
    final staffTimer = Timer.periodic(staffInterval, (_) => staffTick());
    ref.onDispose(staffTimer.cancel);
    return engine.state;
  }

  /// Runs one intent; publishes the new state, feedback, sound and a save.
  bool act(bool Function(GameEngine e) intent, {bool quiet = false}) {
    final ok = intent(engine);
    _publish(ok, quiet: quiet);
    return ok;
  }

  void _publish(bool ok, {bool quiet = false}) {
    if (!identical(state, engine.state)) {
      state = engine.state;
      ref.read(saveManagerProvider).schedule(state);
    }
    final audio = ref.read(audioProvider);
    if (!ok) {
      if (engine.lastHint != null) {
        audio.play(Sfx.boop);
        ref
            .read(feedbackProvider.notifier)
            .push(GameFeedback(serial: ++_serial, hint: engine.lastHint));
      }
      return;
    }
    if (!quiet) audio.onEvents(engine.lastEvents);
    final done = engine.lastCompletion;
    if (done != null &&
        done.mission.kind == MissionKind.challenge &&
        challengeStartedAt != null) {
      engine.recordChallenge(
        done.mission.missionId,
        DateTime.now().difference(challengeStartedAt!).inSeconds,
      );
      challengeStartedAt = null;
      state = engine.state;
      ref.read(saveManagerProvider).schedule(state);
    }
    if (engine.lastCompletion != null ||
        engine.lastGrant.coins > 0 ||
        engine.lastGrant.stars > 0) {
      ref
          .read(feedbackProvider.notifier)
          .push(
            GameFeedback(
              serial: ++_serial,
              events: engine.lastEvents,
              grant: engine.lastGrant,
              completion: engine.lastCompletion,
            ),
          );
    }
  }

  // Convenience intents used by several screens.
  bool startMission(String id) {
    final ok = act((e) => e.startMission(id));
    if (ok) {
      final m = engine.activeMission;
      challengeStartedAt = m?.kind == MissionKind.challenge
          ? DateTime.now()
          : null;
    }
    return ok;
  }

  void abandonMission() {
    engine.abandonMission();
    _publish(true, quiet: true);
  }

  bool goodNight() => act((e) => e.goodNight());

  /// Background helpers: called by the shell every few seconds.
  void staffTick() {
    if (!engine.state.settings.staffAutomation) return;
    if (!engine.hotel.staff.any(
      (s) => s.hired && s.assignedDepartment != null,
    )) {
      return;
    }
    if (engine.hotel.openTasks.isEmpty) return;
    act((e) => e.runShift(), quiet: true);
  }

  void updateSettings(GameSettings s) {
    engine.updateSettings(s);
    ref.read(audioProvider).apply(s);
    _publish(true, quiet: true);
  }

  void markTutorial(String key) {
    engine.markTutorial(key);
    _publish(true, quiet: true);
  }

  void recordChallenge(String id, int seconds) {
    engine.recordChallenge(id, seconds);
    _publish(true, quiet: true);
  }

  Future<void> resetGame() async {
    await ref.read(saveManagerProvider).reset();
    final settings = engine.state.settings;
    engine = GameEngine.newGame(
      seed: DateTime.now().millisecondsSinceEpoch % 100000,
    );
    engine.updateSettings(settings);
    state = engine.state;
    ref.read(saveManagerProvider).schedule(state);
  }

  Future<void> flush() => ref.read(saveManagerProvider).saveNow(engine.state);
}

final gameProvider = NotifierProvider<HotelGameController, GameState>(
  HotelGameController.new,
);

/// `ref.act((e) => e.greet(id))` from any widget.
extension GameActs on WidgetRef {
  bool act(bool Function(GameEngine e) intent, {bool quiet = false}) =>
      read(gameProvider.notifier).act(intent, quiet: quiet);
}

/// Shows a friendly hint without running an intent (e.g. a locked door).
void showHint(WidgetRef ref, Hint h) {
  ref.read(audioProvider).play(Sfx.boop);
  ref
      .read(feedbackProvider.notifier)
      .push(
        GameFeedback(serial: DateTime.now().microsecondsSinceEpoch, hint: h),
      );
}
