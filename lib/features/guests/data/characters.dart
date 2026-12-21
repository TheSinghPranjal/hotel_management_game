/// Original character roster. Pure data (colours as ARGB ints) so the engine
/// can reference characters without Flutter.
enum Species {
  panda,
  bunny,
  cat,
  puppy,
  fox,
  lion,
  penguin,
  turtle,
  mouse,
  bear,
  raccoon,
  beaver,
  sheep,
  squirrel,
  otter,
  goat,
}

enum Accessory {
  none,
  scarf,
  bow,
  hat,
  glasses,
  bandana,
  flower,
  backpack,
  cap,
  chefHat,
  bellhopCap,
  apron,
  headband,
  toolbelt,
  crown,
  sunhat,
  whistle,
}

class CharacterDef {
  const CharacterDef({
    required this.id,
    required this.name,
    required this.species,
    required this.fur,
    required this.fur2,
    required this.outfit,
    this.accessory = Accessory.none,
    this.accent = 0xFFF4D795,
    this.child = false,
  });

  final String id;
  final String name;
  final Species species;

  /// Main fur/skin colour.
  final int fur;

  /// Secondary colour (belly, muzzle, markings).
  final int fur2;
  final int outfit;
  final Accessory accessory;
  final int accent;
  final bool child;
}

const _c = <CharacterDef>[
  // ---- the ten main guests ----
  CharacterDef(
    id: 'milo_panda',
    name: 'Milo the Panda',
    species: Species.panda,
    fur: 0xFFF7F3EC,
    fur2: 0xFF4A4642,
    outfit: 0xFFAAC497,
    accessory: Accessory.scarf,
    accent: 0xFFE69B85,
  ),
  CharacterDef(
    id: 'bella_bunny',
    name: 'Bella the Bunny',
    species: Species.bunny,
    fur: 0xFFF2E6DA,
    fur2: 0xFFF5C9C4,
    outfit: 0xFFD4C7E5,
    accessory: Accessory.bow,
    accent: 0xFFE69B85,
  ),
  CharacterDef(
    id: 'coco_cat',
    name: 'Coco the Cat',
    species: Species.cat,
    fur: 0xFFE9B97F,
    fur2: 0xFFFBEBD5,
    outfit: 0xFFBCDCE9,
    accessory: Accessory.glasses,
    accent: 0xFF8FB6C9,
  ),
  CharacterDef(
    id: 'ollie_puppy',
    name: 'Ollie the Puppy',
    species: Species.puppy,
    fur: 0xFFD9B08C,
    fur2: 0xFF9C7556,
    outfit: 0xFFE69B85,
    accessory: Accessory.bandana,
    accent: 0xFFBCDCE9,
  ),
  CharacterDef(
    id: 'ruby_fox',
    name: 'Ruby the Fox',
    species: Species.fox,
    fur: 0xFFE39361,
    fur2: 0xFFFBF1E4,
    outfit: 0xFFAAC497,
    accessory: Accessory.flower,
    accent: 0xFFF4D795,
  ),
  CharacterDef(
    id: 'leo_lion',
    name: 'Leo the Lion Cub',
    species: Species.lion,
    fur: 0xFFF0C877,
    fur2: 0xFFC98A4B,
    outfit: 0xFFBCDCE9,
    accessory: Accessory.backpack,
    accent: 0xFFE69B85,
    child: true,
  ),
  CharacterDef(
    id: 'kiki_penguin',
    name: 'Kiki the Penguin',
    species: Species.penguin,
    fur: 0xFF5A6474,
    fur2: 0xFFFBF7F0,
    outfit: 0xFFE69B85,
    accessory: Accessory.scarf,
    accent: 0xFFF4D795,
  ),
  CharacterDef(
    id: 'tutu_turtle',
    name: 'Tutu the Turtle',
    species: Species.turtle,
    fur: 0xFFB6CF94,
    fur2: 0xFF8E7A55,
    outfit: 0xFFD4C7E5,
    accessory: Accessory.sunhat,
    accent: 0xFFF4D795,
  ),
  CharacterDef(
    id: 'nino_mouse',
    name: 'Nino the Mouse',
    species: Species.mouse,
    fur: 0xFFC9C2BC,
    fur2: 0xFFF5C9C4,
    outfit: 0xFFF4D795,
    accessory: Accessory.cap,
    accent: 0xFFAAC497,
    child: true,
  ),
  CharacterDef(
    id: 'poppy_bear',
    name: 'Poppy the Bear',
    species: Species.bear,
    fur: 0xFFB88A63,
    fur2: 0xFFE8CBA8,
    outfit: 0xFFE69B85,
    accessory: Accessory.headband,
    accent: 0xFFD4C7E5,
  ),
  // ---- family members ----
  CharacterDef(
    id: 'mei_panda',
    name: 'Mei Panda',
    species: Species.panda,
    fur: 0xFFF7F3EC,
    fur2: 0xFF4A4642,
    outfit: 0xFFD4C7E5,
    accessory: Accessory.flower,
  ),
  CharacterDef(
    id: 'bao_panda',
    name: 'Little Bao',
    species: Species.panda,
    fur: 0xFFF7F3EC,
    fur2: 0xFF4A4642,
    outfit: 0xFFF4D795,
    accessory: Accessory.cap,
    child: true,
  ),
  CharacterDef(
    id: 'bun_bunny',
    name: 'Little Bun',
    species: Species.bunny,
    fur: 0xFFF7F1EA,
    fur2: 0xFFF5C9C4,
    outfit: 0xFFAAC497,
    child: true,
  ),
  CharacterDef(
    id: 'lulu_bunny',
    name: 'Lulu Bunny',
    species: Species.bunny,
    fur: 0xFFDCC7B5,
    fur2: 0xFFF5C9C4,
    outfit: 0xFFE69B85,
    accessory: Accessory.hat,
  ),
  CharacterDef(
    id: 'nina_mouse',
    name: 'Nina Mouse',
    species: Species.mouse,
    fur: 0xFFC9C2BC,
    fur2: 0xFFF5C9C4,
    outfit: 0xFFD4C7E5,
    accessory: Accessory.bow,
    child: true,
  ),
  CharacterDef(
    id: 'mama_mouse',
    name: 'Mama Mouse',
    species: Species.mouse,
    fur: 0xFFBDB4AC,
    fur2: 0xFFF5C9C4,
    outfit: 0xFFAAC497,
    accessory: Accessory.scarf,
  ),
  CharacterDef(
    id: 'lily_lion',
    name: 'Lily Lion',
    species: Species.lion,
    fur: 0xFFF3D394,
    fur2: 0xFFD9A066,
    outfit: 0xFFE69B85,
    accessory: Accessory.flower,
  ),
  CharacterDef(
    id: 'pip_penguin',
    name: 'Little Pip',
    species: Species.penguin,
    fur: 0xFF6A7585,
    fur2: 0xFFFBF7F0,
    outfit: 0xFFBCDCE9,
    accessory: Accessory.hat,
    child: true,
  ),
  CharacterDef(
    id: 'rusty_fox',
    name: 'Rusty Fox',
    species: Species.fox,
    fur: 0xFFD98552,
    fur2: 0xFFFBF1E4,
    outfit: 0xFFBCDCE9,
    accessory: Accessory.cap,
    child: true,
  ),
  CharacterDef(
    id: 'benji_bear',
    name: 'Little Benji',
    species: Species.bear,
    fur: 0xFFC49A74,
    fur2: 0xFFEBD3B4,
    outfit: 0xFFAAC497,
    child: true,
  ),
  CharacterDef(
    id: 'daisy_puppy',
    name: 'Daisy Puppy',
    species: Species.puppy,
    fur: 0xFFEDD3B5,
    fur2: 0xFFB98E68,
    outfit: 0xFFD4C7E5,
    accessory: Accessory.bow,
    child: true,
  ),
  CharacterDef(
    id: 'kit_cat',
    name: 'Kit the Kitten',
    species: Species.cat,
    fur: 0xFFB9B0A8,
    fur2: 0xFFF5EFE8,
    outfit: 0xFFF4D795,
    child: true,
  ),
  // ---- staff ----
  CharacterDef(
    id: 'rosa_raccoon',
    name: 'Rosa the Raccoon',
    species: Species.raccoon,
    fur: 0xFFA9A39C,
    fur2: 0xFF5D5853,
    outfit: 0xFFE69B85,
    accessory: Accessory.scarf,
    accent: 0xFFF4D795,
  ),
  CharacterDef(
    id: 'benny_beaver',
    name: 'Benny the Beaver',
    species: Species.beaver,
    fur: 0xFFA87A55,
    fur2: 0xFFE3C39E,
    outfit: 0xFFE69B85,
    accessory: Accessory.bellhopCap,
    accent: 0xFFF4D795,
  ),
  CharacterDef(
    id: 'daisy_sheep',
    name: 'Daisy the Sheep',
    species: Species.sheep,
    fur: 0xFFFBF6EE,
    fur2: 0xFF8D7F74,
    outfit: 0xFFBCDCE9,
    accessory: Accessory.apron,
    accent: 0xFFFFFFFF,
  ),
  CharacterDef(
    id: 'barnaby_bear',
    name: 'Chef Barnaby',
    species: Species.bear,
    fur: 0xFF9C7454,
    fur2: 0xFFE1C39F,
    outfit: 0xFFFBF7F0,
    accessory: Accessory.chefHat,
    accent: 0xFFE69B85,
  ),
  CharacterDef(
    id: 'pip_squirrel',
    name: 'Pip the Squirrel',
    species: Species.squirrel,
    fur: 0xFFD58E5B,
    fur2: 0xFFF6E3CC,
    outfit: 0xFF6F7F94,
    accessory: Accessory.bow,
    accent: 0xFFFBF7F0,
  ),
  CharacterDef(
    id: 'fin_otter',
    name: 'Fin the Otter',
    species: Species.otter,
    fur: 0xFF9A7558,
    fur2: 0xFFE7D2BA,
    outfit: 0xFFE69B85,
    accessory: Accessory.whistle,
    accent: 0xFFFBF7F0,
  ),
  CharacterDef(
    id: 'gus_goat',
    name: 'Gus the Goat',
    species: Species.goat,
    fur: 0xFFEDE5DA,
    fur2: 0xFFB9A58E,
    outfit: 0xFF8FB6C9,
    accessory: Accessory.toolbelt,
    accent: 0xFFF4D795,
  ),
];

final Map<String, CharacterDef> characters = {for (final c in _c) c.id: c};

CharacterDef characterOf(String id) => characters[id] ?? _c.first;

/// The ten headline guests, in introduction order.
const List<String> mainGuests = [
  'milo_panda',
  'bella_bunny',
  'coco_cat',
  'ollie_puppy',
  'ruby_fox',
  'leo_lion',
  'kiki_penguin',
  'tutu_turtle',
  'nino_mouse',
  'poppy_bear',
];

/// Family members who travel with a lead guest.
const Map<String, List<String>> families = {
  'milo_panda': ['mei_panda', 'bao_panda'],
  'bella_bunny': ['lulu_bunny', 'bun_bunny'],
  'coco_cat': ['kit_cat'],
  'ollie_puppy': ['daisy_puppy'],
  'ruby_fox': ['rusty_fox'],
  'leo_lion': ['lily_lion'],
  'kiki_penguin': ['pip_penguin'],
  'nino_mouse': ['mama_mouse', 'nina_mouse'],
  'poppy_bear': ['benji_bear'],
  'tutu_turtle': ['kit_cat'],
};

String shortName(String characterId) {
  final n = characterOf(characterId).name;
  final i = n.indexOf(' the ');
  return i > 0 ? n.substring(0, i) : n;
}
