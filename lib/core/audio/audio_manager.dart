import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../features/settings/domain/game_settings.dart';
import '../engine/enums.dart';
import '../engine/game_event.dart';

enum Sfx {
  bell,
  boop,
  chirp,
  clink,
  coin,
  door,
  elevator,
  fluff,
  footsteps,
  hammer,
  pop,
  sparkle,
  splash,
  success,
  swish,
  trolley,
  washer,
  water,
}

/// Sound effects, the music loop and optional read-aloud voice.
/// Every call is fire-and-forget and never throws into the game.
abstract interface class GameAudio {
  void apply(GameSettings s);
  void play(Sfx s);
  void say(String text);
  void onEvents(List<GameEvent> events);
  void pauseAll();
  void resume();
  void dispose();
}

/// No-op audio (tests / widget previews).
class SilentAudio implements GameAudio {
  @override
  void apply(GameSettings s) {}
  @override
  void play(Sfx s) {}
  @override
  void say(String text) {}
  @override
  void onEvents(List<GameEvent> events) {}
  @override
  void pauseAll() {}
  @override
  void resume() {}
  @override
  void dispose() {}
}

class AudioManager implements GameAudio {
  AudioManager();

  final _music = AudioPlayer(playerId: 'music');
  final List<AudioPlayer> _pool = List.generate(
    5,
    (i) => AudioPlayer(playerId: 'sfx$i'),
  );
  int _next = 0;
  FlutterTts? _tts;
  GameSettings _settings = const GameSettings();
  bool _musicStarted = false;
  bool _paused = false;
  final Map<Sfx, DateTime> _lastPlayed = {};

  @override
  void apply(GameSettings s) {
    _settings = s;
    _guard(() async {
      if (s.musicOn && !_paused) {
        if (!_musicStarted) {
          _musicStarted = true;
          await _music.setReleaseMode(ReleaseMode.loop);
          await _music.setVolume(.35);
          await _music.play(AssetSource('audio/music_loop.wav'));
        } else {
          await _music.resume();
        }
      } else {
        await _music.pause();
      }
      if (!s.voiceOn) await _tts?.stop();
    });
  }

  @override
  void play(Sfx s) {
    if (!_settings.sfxOn || _paused) return;
    final now = DateTime.now();
    final last = _lastPlayed[s];
    if (last != null && now.difference(last).inMilliseconds < 90) return;
    _lastPlayed[s] = now;
    final p = _pool[_next];
    _next = (_next + 1) % _pool.length;
    _guard(() async {
      await p.stop();
      await p.setVolume(.8);
      await p.play(
        AssetSource('audio/${s.name}.wav'),
        mode: PlayerMode.lowLatency,
      );
    });
  }

  @override
  void say(String text) {
    if (!_settings.voiceOn || _paused) return;
    _guard(() async {
      final tts = _tts ??= FlutterTts();
      await tts.setSpeechRate(.42);
      await tts.setPitch(1.15);
      await tts.stop();
      await tts.speak(text);
    });
  }

  @override
  void onEvents(List<GameEvent> events) {
    if (events.isEmpty) return;
    final s = sfxForEvents(events);
    if (s != null) play(s);
  }

  @override
  void pauseAll() {
    _paused = true;
    _guard(() async {
      await _music.pause();
      await _tts?.stop();
    });
  }

  @override
  void resume() {
    _paused = false;
    apply(_settings);
  }

  @override
  void dispose() {
    _guard(() async {
      await _music.dispose();
      for (final p in _pool) {
        await p.dispose();
      }
      await _tts?.stop();
    });
  }

  void _guard(Future<void> Function() f) {
    unawaited(
      f().catchError((Object e) {
        if (kDebugMode) debugPrint('audio: $e');
      }),
    );
  }
}

/// The one most meaningful sound for a batch of events.
Sfx? sfxForEvents(List<GameEvent> events) {
  const priority = [
    GameEventType.missionCompleted,
    GameEventType.propertyUnlocked,
    GameEventType.roomInspected,
    GameEventType.checkedOut,
    GameEventType.checkedIn,
    GameEventType.issueFixed,
  ];
  for (final t in priority) {
    if (events.any((e) => e.type == t)) return _sfxFor(t);
  }
  return _sfxFor(events.last.type);
}

Sfx? _sfxFor(GameEventType t) => switch (t) {
  GameEventType.missionCompleted ||
  GameEventType.propertyUnlocked => Sfx.success,
  GameEventType.roomInspected || GameEventType.issueFixed => Sfx.sparkle,
  GameEventType.checkedOut || GameEventType.coinsEarned => Sfx.coin,
  GameEventType.checkedIn || GameEventType.guestArrived => Sfx.bell,
  GameEventType.keyGiven || GameEventType.keyReturned => Sfx.clink,
  GameEventType.guided => Sfx.footsteps,
  GameEventType.bedMade || GameEventType.pillowPlaced => Sfx.fluff,
  GameEventType.bathroomCleaned => Sfx.water,
  GameEventType.washStarted => Sfx.washer,
  GameEventType.propertySwitched => Sfx.door,
  _ => _byName(t.name),
};

Sfx? _byName(String n) {
  if (n.contains('luggage')) return Sfx.trolley;
  if (n.contains('clean') || n.contains('chore')) return Sfx.swish;
  if (n.contains('cook') || n.contains('served') || n.contains('dish')) {
    return Sfx.clink;
  }
  if (n.contains('wash') || n.contains('laundry')) return Sfx.washer;
  if (n.contains('fix') || n.contains('issue')) return Sfx.hammer;
  if (n.contains('upgrade') || n.contains('decor')) return Sfx.sparkle;
  if (n.contains('greet')) return Sfx.chirp;
  if (n.contains('night')) return Sfx.fluff;
  return Sfx.pop;
}
