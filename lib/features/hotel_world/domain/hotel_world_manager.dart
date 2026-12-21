import '../../../core/engine/enums.dart';
import '../../facilities/domain/facility_state.dart';
import '../../progression/data/properties.dart';
import '../../progression/domain/hotel_progress.dart';
import '../../restaurant/domain/restaurant_state.dart';
import '../../rooms/domain/entities/hotel_room.dart';
import '../../staff/domain/staff_manager.dart';
import 'hotel_state.dart';

/// Room layout shared by every property: (number, type, floor).
const List<(int, RoomType, int)> roomLayout = [
  (101, RoomType.standard, 1),
  (102, RoomType.twin, 1),
  (103, RoomType.family, 1),
  (104, RoomType.standard, 1),
  (201, RoomType.deluxe, 2),
  (202, RoomType.gardenView, 2),
  (203, RoomType.kidsTheme, 2),
  (204, RoomType.family, 2),
  (301, RoomType.vipSuite, 3),
  (302, RoomType.honeymoon, 3),
];

const Map<ItemType, int> startingInventory = {
  ItemType.towel: 12,
  ItemType.sheet: 6,
  ItemType.soap: 8,
  ItemType.toiletPaper: 8,
};

class HotelWorldManager {
  const HotelWorldManager();

  static const _progress = HotelProgressManager();

  HotelState createProperty(
    PropertyDef def,
    int missionsCompleted, {
    int seed = 1,
  }) {
    final s = HotelState(
      propertyId: def.id,
      seed:
          seed + def.id.codeUnits.fold<int>(0, (a, c) => (a * 31 + c) % 100003),
      rooms: [
        for (final (n, type, floor) in roomLayout)
          HotelRoom(
            roomId: 'r$n',
            roomNumber: n,
            roomType: type,
            floorNumber: floor,
            roomState: RoomState.locked,
          ),
      ],
      staff: staffRoster,
      facilities: {
        for (final f in FacilityId.values) f: FacilityState(facilityId: f),
      },
      inventory: startingInventory,
      restaurant: RestaurantState.initial(),
    );
    return syncUnlocks(s, missionsCompleted);
  }

  /// Opens facilities and floors that progress now allows. Idempotent.
  HotelState syncUnlocks(HotelState s, int missionsCompleted) {
    final b = HotelBuilder(s);
    var changed = false;
    for (final f in FacilityId.values) {
      final st = b.facilities[f] ?? FacilityState(facilityId: f);
      final open = _progress.facilityUnlocked(f, missionsCompleted);
      if (open && !st.unlocked) {
        b.facilities[f] = st.copyWith(unlocked: true, condition: 80);
        changed = true;
      } else if (!b.facilities.containsKey(f)) {
        b.facilities[f] = st;
        changed = true;
      }
    }
    for (final r in b.rooms.values.toList()) {
      if (r.roomState == RoomState.locked &&
          _progress.floorUnlocked(r.floorNumber, missionsCompleted)) {
        b.rooms[r.roomId] = r.copyWith(roomState: RoomState.ready);
        changed = true;
      }
    }
    // Make sure newly added roster members exist in old saves.
    for (final m in staffRoster) {
      if (!b.staff.containsKey(m.staffId)) {
        b.staff[m.staffId] = m;
        changed = true;
      }
    }
    if (!changed) return s;
    b.tick = s.tick;
    return b.build();
  }

  List<int> unlockedFloors(HotelState s) =>
      s.rooms
          .where((r) => r.roomState != RoomState.locked)
          .map((r) => r.floorNumber)
          .toSet()
          .toList()
        ..sort();
}

/// Unlocking and switching between hotel locations.
class HotelExpansionManager {
  const HotelExpansionManager();

  List<PropertyDef> newlyUnlocked(HotelProgress p) => properties
      .where(
        (d) =>
            p.missionsCompleted >= d.unlockAfterMissions &&
            !p.unlockedProperties.contains(d.id),
      )
      .toList();

  bool isUnlocked(HotelProgress p, String id) =>
      p.unlockedProperties.contains(id);
}
