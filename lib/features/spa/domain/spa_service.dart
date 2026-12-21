import '../../../core/engine/enums.dart';
import '../../facilities/data/chore_catalog.dart';
import '../../facilities/domain/facility_chore_service.dart';
import '../../hotel_world/domain/hotel_state.dart';

/// Gentle, fictional spa care: towels, slippers, relax room, calm lights, foot bath, products, cleaning. No medical treatments.
class SpaService {
  const SpaService();

  static const _engine = FacilityChoreService();
  static const facility = FacilityId.spa;

  List<ChoreDef> get chores => choresFor(facility);

  ActionResult startChore(HotelState s, String choreId) =>
      _engine.start(s, facility, choreId);

  ActionResult completeTarget(HotelState s, int index, {ItemType? item}) =>
      _engine.apply(s, facility, index, item: item);

  int condition(HotelState s) => s.facilities[facility]?.condition ?? 0;
}
