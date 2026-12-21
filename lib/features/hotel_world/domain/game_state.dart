import '../../../core/utilities/json.dart';
import '../../progression/domain/hotel_progress.dart';
import '../../settings/domain/game_settings.dart';
import 'hotel_state.dart';

/// Everything that is saved: global progress, settings and every property.
class GameState {
  const GameState({
    this.schemaVersion = currentSchema,
    required this.progress,
    this.settings = const GameSettings(),
    required this.activePropertyId,
    required this.properties,
  });

  static const int currentSchema = 1;

  final int schemaVersion;
  final HotelProgress progress;
  final GameSettings settings;
  final String activePropertyId;
  final Map<String, HotelState> properties;

  HotelState get hotel => properties[activePropertyId]!;

  GameState copyWith({
    HotelProgress? progress,
    GameSettings? settings,
    String? activePropertyId,
    Map<String, HotelState>? properties,
  }) => GameState(
    schemaVersion: schemaVersion,
    progress: progress ?? this.progress,
    settings: settings ?? this.settings,
    activePropertyId: activePropertyId ?? this.activePropertyId,
    properties: properties ?? this.properties,
  );

  GameState withHotel(HotelState h) =>
      copyWith(properties: {...properties, h.propertyId: h});

  Map<String, dynamic> toJson() => {
    'schemaVersion': schemaVersion,
    'progress': progress.toJson(),
    'settings': settings.toJson(),
    'activePropertyId': activePropertyId,
    'properties': {for (final e in properties.entries) e.key: e.value.toJson()},
  };

  factory GameState.fromJson(Map<String, dynamic> j) {
    final props = <String, HotelState>{};
    mapOf(j['properties']).forEach((k, v) {
      props[k] = HotelState.fromJson(mapOf(v));
    });
    return GameState(
      schemaVersion: intOf(j['schemaVersion'], currentSchema),
      progress: HotelProgress.fromJson(mapOf(j['progress'])),
      settings: GameSettings.fromJson(mapOf(j['settings'])),
      activePropertyId: (j['activePropertyId'] as String?) ?? 'garden_inn',
      properties: props,
    );
  }
}
