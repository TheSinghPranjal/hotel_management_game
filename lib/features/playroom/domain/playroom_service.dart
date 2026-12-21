import '../../../core/engine/enums.dart';
import '../../facilities/data/chore_catalog.dart';
import '../../facilities/domain/facility_chore_service.dart';
import '../../hotel_world/domain/hotel_state.dart';

/// Children's playroom: toys, toy box, crumbs, books, playing together, ball pit.
class PlayroomService {
  const PlayroomService();

  static const _engine = FacilityChoreService();
  static const facility = FacilityId.playroom;

  List<ChoreDef> get chores => choresFor(facility);

  ActionResult startChore(HotelState s, String choreId) =>
      _engine.start(s, facility, choreId);

  ActionResult completeTarget(HotelState s, int index, {ItemType? item}) =>
      _engine.apply(s, facility, index, item: item);

  int condition(HotelState s) => s.facilities[facility]?.condition ?? 0;
}
