import '../engine/enums.dart';

Map<ItemType, int> itemMapFromJson(Object? json) {
  final out = <ItemType, int>{};
  if (json is Map) {
    json.forEach((k, v) {
      final t = enumByNameOrNull(ItemType.values, k);
      if (t != null && v is num) out[t] = v.toInt();
    });
  }
  return out;
}

Map<String, int> itemMapToJson(Map<ItemType, int> m) => {
  for (final e in m.entries) e.key.name: e.value,
};

List<String> stringList(Object? json) =>
    json is List ? json.map((e) => e.toString()).toList() : <String>[];

Set<int> intSet(Object? json) => json is List
    ? json.whereType<num>().map((e) => e.toInt()).toSet()
    : <int>{};

int intOf(Object? v, [int fallback = 0]) => v is num ? v.toInt() : fallback;

double doubleOf(Object? v, [double fallback = 0]) =>
    v is num ? v.toDouble() : fallback;

bool boolOf(Object? v, [bool fallback = false]) => v is bool ? v : fallback;

String? strOrNull(Object? v) => v is String ? v : null;

List<Map<String, dynamic>> mapList(Object? json) => json is List
    ? json.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
    : <Map<String, dynamic>>[];

Map<String, dynamic> mapOf(Object? json) =>
    json is Map ? Map<String, dynamic>.from(json) : <String, dynamic>{};

/// Adds [delta] to a count map entry, removing entries that reach zero.
Map<ItemType, int> addCount(Map<ItemType, int> m, ItemType t, int delta) {
  final out = Map<ItemType, int>.of(m);
  final v = (out[t] ?? 0) + delta;
  if (v <= 0) {
    out.remove(t);
  } else {
    out[t] = v;
  }
  return out;
}
