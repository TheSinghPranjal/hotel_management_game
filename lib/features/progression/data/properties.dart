/// Hotel locations. Adding a location = adding one entry here (+ scenery).
enum Scenery { meadow, seaside, mountain, forest, snow, castle, tropical }

class PropertyDef {
  const PropertyDef({
    required this.id,
    required this.name,
    required this.unlockAfterMissions,
    required this.scenery,
    required this.accent,
    required this.wall,
    required this.sky,
    required this.ground,
    required this.features,
  });

  final String id;
  final String name;
  final int unlockAfterMissions;
  final Scenery scenery;
  final int accent;
  final int wall;
  final int sky;
  final int ground;
  final List<String> features;
}

const List<PropertyDef> properties = [
  PropertyDef(
    id: 'garden_inn',
    name: 'Sunny Garden Inn',
    unlockAfterMissions: 0,
    scenery: Scenery.meadow,
    accent: 0xFFE69B85,
    wall: 0xFFEADBC8,
    sky: 0xFFBCDCE9,
    ground: 0xFFAAC497,
    features: ['Flower meadow', 'Cosy rooms', 'Garden'],
  ),
  PropertyDef(
    id: 'seaside',
    name: 'Seaside Resort',
    unlockAfterMissions: 20,
    scenery: Scenery.seaside,
    accent: 0xFF8FB6C9,
    wall: 0xFFF3E6D3,
    sky: 0xFFBCDCE9,
    ground: 0xFFF1DDB0,
    features: ['Ocean-view rooms', 'Beach games', 'Boat trips'],
  ),
  PropertyDef(
    id: 'mountain',
    name: 'Mountain Lodge',
    unlockAfterMissions: 35,
    scenery: Scenery.mountain,
    accent: 0xFFB99070,
    wall: 0xFFE3CFB4,
    sky: 0xFFC9DDE8,
    ground: 0xFF9DB98A,
    features: ['Wooden rooms', 'Fireplace', 'Mountain restaurant'],
  ),
  PropertyDef(
    id: 'forest',
    name: 'Forest Retreat',
    unlockAfterMissions: 50,
    scenery: Scenery.forest,
    accent: 0xFF8DAA7C,
    wall: 0xFFE6DCC6,
    sky: 0xFFD0DFC2,
    ground: 0xFF94B27F,
    features: ['Nature rooms', 'Picnic area', 'Wildlife watching'],
  ),
  PropertyDef(
    id: 'snow',
    name: 'Snow Resort',
    unlockAfterMissions: 65,
    scenery: Scenery.snow,
    accent: 0xFFB5A3D6,
    wall: 0xFFF2EEF5,
    sky: 0xFFD6E3EE,
    ground: 0xFFF7F7FA,
    features: ['Snowman garden', 'Hot cocoa', 'Sledding hill'],
  ),
  PropertyDef(
    id: 'castle',
    name: 'Castle Hotel',
    unlockAfterMissions: 80,
    scenery: Scenery.castle,
    accent: 0xFFD4C7E5,
    wall: 0xFFE8E1D6,
    sky: 0xFFD4C7E5,
    ground: 0xFFAAC497,
    features: ['Grand hall', 'Royal rooms', 'Ballroom'],
  ),
  PropertyDef(
    id: 'tropical',
    name: 'Tropical Island Hotel',
    unlockAfterMissions: 95,
    scenery: Scenery.tropical,
    accent: 0xFFF4D795,
    wall: 0xFFF7EBD5,
    sky: 0xFFAED8E6,
    ground: 0xFFF3E0B0,
    features: ['Lagoon', 'Hammocks', 'Palm garden'],
  ),
];

PropertyDef propertyById(String id) =>
    properties.firstWhere((p) => p.id == id, orElse: () => properties.first);
