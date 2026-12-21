import '../../../core/engine/enums.dart';
import '../../hotel_world/domain/hotel_state.dart';
import '../data/decor_catalog.dart';
import 'placed_decor.dart';

/// Furniture placement per room (area key = room id) or area (facility name).
class RoomDecorationService {
  const RoomDecorationService();

  static const int maxPerArea = 14;

  ActionResult place(
    HotelState s,
    String areaKey,
    String itemId,
    double x,
    double y, {
    required int stars,
  }) {
    final b = HotelBuilder(s);
    final def = decorById(itemId);
    if (def == null) return b.fail(Hint.notFound);
    if (stars < def.unlockStars) return b.fail(Hint.notEnoughStars);
    final list = b.decor[areaKey] ?? <PlacedDecor>[];
    if (list.length >= maxPerArea) return b.fail(Hint.trolleyFull);
    list.add(
      PlacedDecor(
        uid: b.newId('d'),
        itemId: itemId,
        x: x.clamp(0.0, 1.0),
        y: y.clamp(0.0, 1.0),
      ),
    );
    b.decor[areaKey] = list;
    _cheer(b, areaKey);
    b.emit(GameEventType.decorPlaced, roomId: areaKey, tags: [def.kind.name]);
    return b.ok();
  }

  ActionResult move(
    HotelState s,
    String areaKey,
    String uid,
    double x,
    double y,
  ) => _edit(s, areaKey, uid, (d) => d.copyWith(x: x, y: y));

  ActionResult recolor(HotelState s, String areaKey, String uid) =>
      _edit(s, areaKey, uid, (d) {
        final n = decorById(d.itemId)?.variants.length ?? 1;
        return d.copyWith(variant: (d.variant + 1) % n);
      });

  ActionResult remove(HotelState s, String areaKey, String uid) {
    final b = HotelBuilder(s);
    final list = b.decor[areaKey];
    if (list == null || !list.any((d) => d.uid == uid)) {
      return b.fail(Hint.notFound);
    }
    list.removeWhere((d) => d.uid == uid);
    return b.ok();
  }

  ActionResult _edit(
    HotelState s,
    String areaKey,
    String uid,
    PlacedDecor Function(PlacedDecor) f,
  ) {
    final b = HotelBuilder(s);
    final list = b.decor[areaKey];
    final i = list?.indexWhere((d) => d.uid == uid) ?? -1;
    if (i < 0) return b.fail(Hint.notFound);
    list![i] = f(list[i]);
    return b.ok();
  }

  /// A nicely decorated room makes its guest a little happier.
  void _cheer(HotelBuilder b, String areaKey) {
    final room = b.rooms[areaKey];
    final g = b.guests[room?.assignedGuestId];
    if (g != null) {
      b.guests[g.guestId] = g.copyWith(satisfaction: g.satisfaction + 2);
    }
  }
}
