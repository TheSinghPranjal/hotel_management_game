import '../../core/engine/enums.dart';
import '../../features/hotel_world/domain/hotel_state.dart';
import '../../features/missions/domain/hotel_mission.dart';

/// An area of the hotel the child can visit.
class Area {
  const Area(
    this.id,
    this.label,
    this.route,
    this.icon, {
    this.facility,
    this.departments = const {},
  });
  final String id;
  final String label;
  final String route;
  final ItemType icon;
  final FacilityId? facility;
  final Set<Department> departments;

  bool open(HotelState h) =>
      facility == null || (h.facilities[facility]?.unlocked ?? false);
}

const List<Area> areas = [
  Area(
    'lobby',
    'Lobby',
    '/hotel/lobby',
    ItemType.key,
    departments: {Department.reception},
  ),
  Area(
    'floors',
    'Rooms',
    '/hotel/floors',
    ItemType.pillow,
    departments: {Department.housekeeping},
  ),
  Area(
    'luggage',
    'Luggage',
    '/hotel/luggage',
    ItemType.suitcase,
    departments: {Department.bellhop},
  ),
  Area(
    'room-service',
    'Room service',
    '/hotel/room-service',
    ItemType.breakfastTray,
  ),
  Area(
    'restaurant',
    'Restaurant',
    '/hotel/restaurant',
    ItemType.pancakes,
    facility: FacilityId.restaurant,
    departments: {Department.kitchen, Department.restaurant},
  ),
  Area(
    'laundry',
    'Laundry',
    '/hotel/laundry',
    ItemType.towel,
    facility: FacilityId.laundry,
    departments: {Department.laundry},
  ),
  Area(
    'pool',
    'Pool',
    '/hotel/facility/pool',
    ItemType.floatie,
    facility: FacilityId.pool,
    departments: {Department.pool},
  ),
  Area(
    'spa',
    'Spa',
    '/hotel/facility/spa',
    ItemType.candle,
    facility: FacilityId.spa,
    departments: {Department.spa},
  ),
  Area(
    'playroom',
    'Playroom',
    '/hotel/facility/playroom',
    ItemType.blocks,
    facility: FacilityId.playroom,
    departments: {Department.playroom},
  ),
  Area(
    'workshop',
    'Workshop',
    '/hotel/maintenance',
    ItemType.toolbox,
    facility: FacilityId.workshop,
    departments: {Department.maintenance},
  ),
  Area(
    'garden',
    'Garden',
    '/hotel/facility/garden',
    ItemType.flower,
    facility: FacilityId.garden,
    departments: {Department.garden},
  ),
  Area(
    'rooftop',
    'Rooftop',
    '/hotel/facility/rooftop',
    ItemType.lantern,
    facility: FacilityId.rooftop,
    departments: {Department.events},
  ),
];

/// Where to go to work on a mission objective.
String routeForObjective(Objective o, HotelMission m) {
  switch (o.type) {
    case ObjectiveType.greet:
    case ObjectiveType.viewRooms:
    case ObjectiveType.assignRoom:
    case ObjectiveType.giveKey:
    case ObjectiveType.checkIn:
    case ObjectiveType.guide:
    case ObjectiveType.checkout:
    case ObjectiveType.happyCheckout:
    case ObjectiveType.night:
      return '/hotel/lobby';
    case ObjectiveType.luggage:
      return '/hotel/luggage';
    case ObjectiveType.chore:
      final f = o.filter?.split(':').first;
      final fac =
          FacilityId.values.where((e) => e.name == f).firstOrNull ?? m.location;
      return fac == FacilityId.laundry
          ? '/hotel/laundry'
          : '/hotel/facility/${fac.name}';
    case ObjectiveType.bed:
    case ObjectiveType.towels:
    case ObjectiveType.bathroom:
    case ObjectiveType.toiletries:
    case ObjectiveType.collectLinen:
    case ObjectiveType.cleanRoom:
      return '/hotel/floors';
    case ObjectiveType.decorate:
      return '/makeover';
    case ObjectiveType.laundryFold:
      return '/hotel/laundry';
    case ObjectiveType.roomService:
      return '/hotel/room-service';
    case ObjectiveType.cook:
    case ObjectiveType.serve:
    case ObjectiveType.clearTable:
    case ObjectiveType.washDishes:
    case ObjectiveType.refillBuffet:
      return '/hotel/restaurant';
    case ObjectiveType.fix:
      return '/hotel/maintenance';
    case ObjectiveType.hire:
    case ObjectiveType.assign:
      return '/hotel/staff';
    case ObjectiveType.upgrade:
      return '/hotel/upgrades';
  }
}

String routeForTask(TaskType t, {String? roomId, FacilityId? facility}) =>
    switch (t) {
      TaskType.checkIn || TaskType.checkout => '/hotel/lobby',
      TaskType.luggage => '/hotel/luggage',
      TaskType.housekeeping || TaskType.inspection =>
        roomId != null ? '/hotel/room/$roomId' : '/hotel/floors',
      TaskType.roomService => '/hotel/room-service',
      TaskType.restaurantOrder ||
      TaskType.buffet ||
      TaskType.dishes => '/hotel/restaurant',
      TaskType.facilityChore =>
        facility == FacilityId.laundry
            ? '/hotel/laundry'
            : '/hotel/facility/${(facility ?? FacilityId.lobby).name}',
      TaskType.laundry => '/hotel/laundry',
      TaskType.maintenance => '/hotel/maintenance',
    };

ItemType facilityIcon(FacilityId f) => switch (f) {
  FacilityId.lobby => ItemType.key,
  FacilityId.rooms => ItemType.pillow,
  FacilityId.laundry => ItemType.towel,
  FacilityId.restaurant => ItemType.pancakes,
  FacilityId.pool => ItemType.floatie,
  FacilityId.spa => ItemType.candle,
  FacilityId.playroom => ItemType.blocks,
  FacilityId.workshop => ItemType.toolbox,
  FacilityId.garden => ItemType.flower,
  FacilityId.rooftop => ItemType.lantern,
};
