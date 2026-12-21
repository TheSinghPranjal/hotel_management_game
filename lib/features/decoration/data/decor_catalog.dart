enum DecorCategory { basic, family, premium, vip, theme }

enum DecorKind {
  bed,
  sofa,
  armchair,
  chair,
  table,
  lamp,
  curtain,
  rug,
  picture,
  mirror,
  plant,
  shelf,
  teddy,
  toyTrain,
  vase,
  clock,
  bunting,
  lantern,
  fishbowl,
  rockingHorse,
}

class DecorDef {
  const DecorDef(
    this.id,
    this.name,
    this.kind,
    this.category,
    this.unlockStars,
    this.variants,
  );
  final String id;
  final String name;
  final DecorKind kind;
  final DecorCategory category;
  final int unlockStars;

  /// Colour variants (ARGB).
  final List<int> variants;
}

const _warm = [0xFFE69B85, 0xFFAAC497, 0xFFBCDCE9, 0xFFD4C7E5];
const _wood = [0xFFB99070, 0xFFD2B48C, 0xFF8E6B4E, 0xFFEADBC8];
const _soft = [0xFFF4D795, 0xFFE69B85, 0xFFD0DFC2, 0xFFD4C7E5];

const List<DecorDef> decorCatalog = [
  DecorDef(
    'plant_small',
    'Little plant',
    DecorKind.plant,
    DecorCategory.basic,
    0,
    _soft,
  ),
  DecorDef(
    'rug_round',
    'Round rug',
    DecorKind.rug,
    DecorCategory.basic,
    0,
    _warm,
  ),
  DecorDef(
    'lamp_table',
    'Table lamp',
    DecorKind.lamp,
    DecorCategory.basic,
    0,
    _soft,
  ),
  DecorDef(
    'picture_hill',
    'Hill picture',
    DecorKind.picture,
    DecorCategory.basic,
    0,
    _warm,
  ),
  DecorDef(
    'chair_wood',
    'Wooden chair',
    DecorKind.chair,
    DecorCategory.basic,
    3,
    _wood,
  ),
  DecorDef(
    'table_small',
    'Small table',
    DecorKind.table,
    DecorCategory.basic,
    3,
    _wood,
  ),
  DecorDef(
    'curtain_flower',
    'Flower curtains',
    DecorKind.curtain,
    DecorCategory.basic,
    6,
    _warm,
  ),
  DecorDef(
    'vase_tulip',
    'Tulip vase',
    DecorKind.vase,
    DecorCategory.basic,
    6,
    _soft,
  ),
  DecorDef(
    'clock_round',
    'Round clock',
    DecorKind.clock,
    DecorCategory.basic,
    9,
    _wood,
  ),
  DecorDef(
    'mirror_oval',
    'Oval mirror',
    DecorKind.mirror,
    DecorCategory.basic,
    12,
    _wood,
  ),
  DecorDef(
    'teddy',
    'Teddy bear',
    DecorKind.teddy,
    DecorCategory.family,
    15,
    _wood,
  ),
  DecorDef(
    'shelf_books',
    'Book shelf',
    DecorKind.shelf,
    DecorCategory.family,
    18,
    _wood,
  ),
  DecorDef(
    'armchair_comfy',
    'Comfy armchair',
    DecorKind.armchair,
    DecorCategory.family,
    21,
    _warm,
  ),
  DecorDef(
    'bunting',
    'Party bunting',
    DecorKind.bunting,
    DecorCategory.family,
    24,
    _warm,
  ),
  DecorDef(
    'toy_train',
    'Toy train',
    DecorKind.toyTrain,
    DecorCategory.family,
    27,
    _warm,
  ),
  DecorDef(
    'plant_big',
    'Big leafy plant',
    DecorKind.plant,
    DecorCategory.family,
    30,
    _soft,
  ),
  DecorDef(
    'rug_long',
    'Long stripy rug',
    DecorKind.rug,
    DecorCategory.family,
    33,
    _soft,
  ),
  DecorDef(
    'lamp_floor',
    'Floor lamp',
    DecorKind.lamp,
    DecorCategory.premium,
    40,
    _wood,
  ),
  DecorDef(
    'sofa_two',
    'Two-seat sofa',
    DecorKind.sofa,
    DecorCategory.premium,
    45,
    _warm,
  ),
  DecorDef(
    'picture_sea',
    'Seaside painting',
    DecorKind.picture,
    DecorCategory.premium,
    50,
    _soft,
  ),
  DecorDef(
    'fishbowl',
    'Goldfish bowl',
    DecorKind.fishbowl,
    DecorCategory.premium,
    55,
    _warm,
  ),
  DecorDef(
    'lantern_paper',
    'Paper lantern',
    DecorKind.lantern,
    DecorCategory.premium,
    60,
    _soft,
  ),
  DecorDef(
    'bed_canopy',
    'Canopy bed',
    DecorKind.bed,
    DecorCategory.premium,
    70,
    _warm,
  ),
  DecorDef(
    'mirror_gold',
    'Golden mirror',
    DecorKind.mirror,
    DecorCategory.vip,
    90,
    [0xFFE4C06A, 0xFFD9B08C, 0xFFE69B85, 0xFFD4C7E5],
  ),
  DecorDef(
    'sofa_velvet',
    'Velvet sofa',
    DecorKind.sofa,
    DecorCategory.vip,
    110,
    [0xFFB5A3D6, 0xFFE69B85, 0xFF8FB6C9, 0xFFAAC497],
  ),
  DecorDef(
    'clock_grand',
    'Grand clock',
    DecorKind.clock,
    DecorCategory.vip,
    130,
    _wood,
  ),
  DecorDef(
    'vase_roses',
    'Rose vase',
    DecorKind.vase,
    DecorCategory.vip,
    150,
    _warm,
  ),
  DecorDef(
    'rocking_horse',
    'Rocking horse',
    DecorKind.rockingHorse,
    DecorCategory.theme,
    80,
    _warm,
  ),
  DecorDef(
    'lantern_star',
    'Star lantern',
    DecorKind.lantern,
    DecorCategory.theme,
    100,
    [0xFFF4D795, 0xFFBCDCE9, 0xFFD4C7E5, 0xFFE69B85],
  ),
  DecorDef(
    'bunting_rainbow',
    'Rainbow bunting',
    DecorKind.bunting,
    DecorCategory.theme,
    120,
    _soft,
  ),
  DecorDef(
    'picture_castle',
    'Castle painting',
    DecorKind.picture,
    DecorCategory.theme,
    160,
    [0xFFD4C7E5, 0xFFBCDCE9, 0xFFF4D795, 0xFFAAC497],
  ),
  DecorDef(
    'teddy_giant',
    'Giant teddy',
    DecorKind.teddy,
    DecorCategory.theme,
    190,
    [0xFFE8CBA8, 0xFFE69B85, 0xFFD4C7E5, 0xFFF7F3EC],
  ),
  DecorDef(
    'plant_palm',
    'Palm in a pot',
    DecorKind.plant,
    DecorCategory.theme,
    220,
    [0xFFAAC497, 0xFF9DBE86, 0xFFD0DFC2, 0xFFB6CF94],
  ),
  DecorDef(
    'bed_star',
    'Starry kids bed',
    DecorKind.bed,
    DecorCategory.theme,
    250,
    [0xFFBCDCE9, 0xFFD4C7E5, 0xFFF4D795, 0xFFE69B85],
  ),
];

DecorDef? decorById(String id) {
  for (final d in decorCatalog) {
    if (d.id == id) return d;
  }
  return null;
}
