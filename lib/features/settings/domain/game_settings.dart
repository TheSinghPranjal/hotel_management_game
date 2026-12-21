import '../../../core/utilities/json.dart';

class GameSettings {
  const GameSettings({
    this.music = true,
    this.sfx = true,
    this.voice = false,
    this.masterMute = false,
    this.challengeTimer = false,
    this.staffAutomation = true,
  });

  final bool music;
  final bool sfx;
  final bool voice;
  final bool masterMute;

  /// Optional relaxed timer in Challenge mode only.
  final bool challengeTimer;
  final bool staffAutomation;

  bool get musicOn => music && !masterMute;
  bool get sfxOn => sfx && !masterMute;
  bool get voiceOn => voice && !masterMute;

  GameSettings copyWith({
    bool? music,
    bool? sfx,
    bool? voice,
    bool? masterMute,
    bool? challengeTimer,
    bool? staffAutomation,
  }) => GameSettings(
    music: music ?? this.music,
    sfx: sfx ?? this.sfx,
    voice: voice ?? this.voice,
    masterMute: masterMute ?? this.masterMute,
    challengeTimer: challengeTimer ?? this.challengeTimer,
    staffAutomation: staffAutomation ?? this.staffAutomation,
  );

  Map<String, dynamic> toJson() => {
    'music': music,
    'sfx': sfx,
    'voice': voice,
    'masterMute': masterMute,
    'challengeTimer': challengeTimer,
    'staffAutomation': staffAutomation,
  };

  factory GameSettings.fromJson(Map<String, dynamic> j) => GameSettings(
    music: boolOf(j['music'], true),
    sfx: boolOf(j['sfx'], true),
    voice: boolOf(j['voice']),
    masterMute: boolOf(j['masterMute']),
    challengeTimer: boolOf(j['challengeTimer']),
    staffAutomation: boolOf(j['staffAutomation'], true),
  );
}
