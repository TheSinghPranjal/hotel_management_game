import '../../../core/utilities/json.dart';

class PlacedDecor {
  const PlacedDecor({
    required this.uid,
    required this.itemId,
    this.variant = 0,
    required this.x,
    required this.y,
  });

  final String uid;
  final String itemId;
  final int variant;

  /// Position relative to the scene (0..1).
  final double x;
  final double y;

  PlacedDecor copyWith({int? variant, double? x, double? y}) => PlacedDecor(
    uid: uid,
    itemId: itemId,
    variant: variant ?? this.variant,
    x: (x ?? this.x).clamp(0.0, 1.0),
    y: (y ?? this.y).clamp(0.0, 1.0),
  );

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'itemId': itemId,
    'variant': variant,
    'x': x,
    'y': y,
  };

  factory PlacedDecor.fromJson(Map<String, dynamic> j) => PlacedDecor(
    uid: j['uid'] as String,
    itemId: j['itemId'] as String,
    variant: intOf(j['variant']),
    x: doubleOf(j['x'], .5),
    y: doubleOf(j['y'], .5),
  );
}
