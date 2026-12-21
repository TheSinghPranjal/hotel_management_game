import '../../../core/engine/enums.dart';
import '../../guests/domain/guest_manager.dart';
import '../domain/hotel_mission.dart';

// ---------------------------------------------------------------------------
// Authoring helpers
// ---------------------------------------------------------------------------
typedef O = ObjectiveType;
typedef F = FacilityId;
typedef I = ItemType;
typedef R = RoomType;
typedef T = GuestType;

Objective o(ObjectiveType t, [int c = 1, String? f]) => Objective(t, c, f);

GuestSpawn g(
  String character, {
  GuestType t = GuestType.single,
  RoomType? room,
  bool req = false,
  int nights = 2,
  List<ItemType> ask = const [],
  List<LuggageKind>? bags,
  int? party,
}) => GuestSpawn(
  characterId: character,
  type: t,
  roomType: room,
  roomTypeRequired: req,
  nights: nights,
  requests: ask,
  luggage: bags,
  partySize: party,
);

HotelMission m(
  int n,
  String title,
  FacilityId loc,
  List<Objective> objectives, {
  MissionSeeds seeds = const MissionSeeds(),
  String? tutorial,
  String intro = '',
  List<StaffRole> staff = const [],
  Map<ItemType, int> extra = const {},
}) => HotelMission(
  missionId: 'm$n',
  number: n,
  title: title,
  location: loc,
  objectives: objectives,
  seeds: seeds,
  tutorial: tutorial,
  intro: intro,
  requiredStaff: staff,
  extraSupplies: extra,
  reward: Reward(coins: 20 + n ~/ 2),
  unlockAfter: n == 1 ? null : 'm${n - 1}',
);

const _two = [LuggageKind.suitcase, LuggageKind.bag];

// ---------------------------------------------------------------------------
// 100 campaign missions
// ---------------------------------------------------------------------------
final List<HotelMission> campaignMissions = [
  // ---------------- 1–10 Little Receptionist ----------------
  m(
    1,
    'Hello, First Guest!',
    F.lobby,
    [o(O.greet)],
    seeds: MissionSeeds(arrivals: [g('milo_panda')]),
    tutorial: 'reception',
    intro: 'Milo is here! Tap him to say hello.',
  ),
  m(
    2,
    'Which Rooms Are Free?',
    F.lobby,
    [o(O.viewRooms)],
    seeds: MissionSeeds(arrivals: [g('bella_bunny')]),
    intro: 'Open the room board to see the sparkly free rooms.',
  ),
  m(
    3,
    'Pick a Room',
    F.lobby,
    [o(O.assignRoom)],
    seeds: MissionSeeds(arrivals: [g('coco_cat')]),
    intro: 'Choose a glowing room for Coco.',
  ),
  m(
    4,
    'Here Is Your Key',
    F.lobby,
    [o(O.giveKey)],
    seeds: MissionSeeds(arrivals: [g('ollie_puppy')]),
    intro: 'Drag the room key to Ollie.',
  ),
  m(
    5,
    'Suitcase Delivery',
    F.lobby,
    [o(O.checkIn), o(O.luggage)],
    seeds: MissionSeeds(arrivals: [g('ruby_fox')]),
    tutorial: 'luggage',
    intro: "Check Ruby in and bring her suitcase to her room.",
  ),
  m(
    6,
    'A Family Arrives',
    F.lobby,
    [o(O.checkIn, 1, 'family'), o(O.luggage, 3)],
    seeds: MissionSeeds(arrivals: [g('milo_panda', t: T.family)]),
    intro: 'The Panda family needs a big family room!',
  ),
  m(
    7,
    'Group Check-In',
    F.lobby,
    [o(O.checkIn, 2)],
    seeds: MissionSeeds(
      arrivals: [
        g('leo_lion', t: T.group),
        g('kiki_penguin'),
      ],
    ),
    intro: 'Leo and Kiki came together. Check them both in.',
  ),
  m(8, 'Welcome Drinks', F.lobby, [
    o(O.chore, 1, 'lobby:welcome_drinks'),
  ], intro: 'Put tasty welcome drinks on the tray.'),
  m(
    9,
    'This Way to the Lift',
    F.lobby,
    [o(O.checkIn, 2), o(O.guide, 2)],
    seeds: MissionSeeds(arrivals: [g('tutu_turtle'), g('nino_mouse')]),
    intro: 'After the key, show each guest to the elevator.',
  ),
  m(
    10,
    'Goodbye, See You Soon',
    F.lobby,
    [o(O.checkout)],
    seeds: MissionSeeds(departing: [g('poppy_bear')]),
    intro: 'Poppy is going home. Take the key back and wave goodbye!',
  ),
  // ---------------- 11–20 Happy Housekeeping ----------------
  m(
    11,
    'Make the Bed',
    F.rooms,
    [o(O.bed)],
    seeds: const MissionSeeds(dirtyRooms: [null]),
    tutorial: 'housekeeping',
    intro: 'Pull up the blanket and fluff the pillows.',
  ),
  m(
    12,
    'Sparkly Clean Room',
    F.rooms,
    [o(O.cleanRoom)],
    seeds: const MissionSeeds(dirtyRooms: [null]),
    intro: 'Clean every bit of the room, then tap the star.',
  ),
  m(
    13,
    'Fresh Towels',
    F.rooms,
    [o(O.towels)],
    seeds: const MissionSeeds(dirtyRooms: [null]),
    intro: 'Hang fresh fluffy towels in the bathroom.',
  ),
  m(
    14,
    'Shiny Bathroom',
    F.rooms,
    [o(O.bathroom)],
    seeds: const MissionSeeds(dirtyRooms: [null]),
    intro: 'Scrub the sink and mirror until they shine.',
  ),
  m(
    15,
    'Soap and Paper',
    F.rooms,
    [o(O.toiletries)],
    seeds: const MissionSeeds(dirtyRooms: [null]),
    intro: 'Refill the soap and the toilet paper.',
  ),
  m(
    16,
    'Laundry Basket',
    F.rooms,
    [o(O.collectLinen, 2)],
    seeds: const MissionSeeds(dirtyRooms: [null]),
    intro: 'Put the used towels in the laundry bag.',
  ),
  m(
    17,
    'Fold the Towels',
    F.laundry,
    [o(O.laundryFold, 4)],
    seeds: const MissionSeeds(dirtyTowels: 4),
    tutorial: 'laundry',
    intro: 'Sort, wash, dry and fold four towels.',
  ),
  m(
    18,
    'Two Rooms Today',
    F.rooms,
    [o(O.cleanRoom, 2)],
    seeds: const MissionSeeds(dirtyRooms: [null, null]),
    intro: 'Two rooms need cleaning. You can do it!',
  ),
  m(19, 'Cozy Decorations', F.rooms, [
    o(O.decorate, 2),
  ], intro: 'Make a room cozy with two decorations.'),
  m(
    20,
    'Ready for a Family',
    F.rooms,
    [o(O.cleanRoom, 1, 'family'), o(O.decorate)],
    seeds: const MissionSeeds(dirtyRooms: [R.family]),
    intro: 'Clean the family room and add something nice.',
  ),
  // ---------------- 21–35 Room Service ----------------
  m(
    21,
    'A Glass of Water',
    F.rooms,
    [o(O.roomService, 1, 'water')],
    seeds: MissionSeeds(
      stayers: [
        g('coco_cat', ask: [I.water]),
      ],
    ),
    tutorial: 'roomService',
    intro: 'Coco is thirsty. Bring water to her room.',
  ),
  m(
    22,
    'Juice Time',
    F.restaurant,
    [o(O.cook, 1, 'juice'), o(O.roomService, 1, 'juice')],
    seeds: MissionSeeds(
      stayers: [
        g('leo_lion', ask: [I.juice]),
      ],
    ),
    tutorial: 'kitchen',
    intro: 'Squeeze fresh juice in the kitchen for Leo.',
  ),
  m(
    23,
    'Breakfast in Bed',
    F.restaurant,
    [o(O.cook, 1, 'breakfastTray'), o(O.roomService, 1, 'breakfastTray')],
    seeds: MissionSeeds(
      stayers: [
        g('bella_bunny', ask: [I.breakfastTray]),
      ],
    ),
    intro: 'Make a breakfast tray and carry it upstairs.',
  ),
  m(
    24,
    'Sandwich Delivery',
    F.restaurant,
    [o(O.roomService, 1, 'sandwich')],
    seeds: MissionSeeds(
      stayers: [
        g('ollie_puppy', ask: [I.sandwich]),
      ],
    ),
    intro: 'Ollie would love a sandwich.',
  ),
  m(
    25,
    'Fruit Basket Surprise',
    F.restaurant,
    [o(O.roomService, 1, 'fruitBasket')],
    seeds: MissionSeeds(
      stayers: [
        g('kiki_penguin', ask: [I.fruitBasket]),
      ],
    ),
    intro: 'A fruit basket with a bow for Kiki.',
  ),
  m(
    26,
    'Fluffy Pillow',
    F.rooms,
    [o(O.roomService, 1, 'extraPillow')],
    seeds: MissionSeeds(
      stayers: [
        g('tutu_turtle', ask: [I.extraPillow]),
      ],
    ),
    intro: 'Tutu wants one more fluffy pillow.',
  ),
  m(
    27,
    'Warm Blanket',
    F.rooms,
    [o(O.roomService, 1, 'blanket')],
    seeds: MissionSeeds(
      stayers: [
        g('nino_mouse', ask: [I.blanket]),
      ],
    ),
    intro: 'Nino is chilly. Bring a warm blanket.',
  ),
  m(
    28,
    'Busy Bell',
    F.rooms,
    [o(O.roomService, 3)],
    seeds: MissionSeeds(
      stayers: [
        g('ruby_fox', ask: [I.water]),
        g('poppy_bear', ask: [I.milk]),
        g('milo_panda', ask: [I.towel]),
      ],
    ),
    intro: 'Three guests rang the bell!',
  ),
  m(
    29,
    'Restock the Supply Room',
    F.laundry,
    [o(O.chore, 1, 'laundry:restock_supplies')],
    intro: 'Put soap and toilet paper on the supply shelf.',
  ),
  m(
    30,
    'The Panda Family Stay',
    F.lobby,
    [o(O.luggage, 3), o(O.roomService, 1)],
    seeds: MissionSeeds(
      arrivals: [
        g('milo_panda', t: T.family, ask: [I.toys]),
      ],
    ),
    intro: 'Check in the Pandas, bring their bags and some toys.',
  ),
  m(
    31,
    'Milk and Cookies',
    F.rooms,
    [o(O.roomService, 1, 'milk')],
    seeds: MissionSeeds(
      stayers: [
        g('bella_bunny', ask: [I.milk, I.cookies]),
      ],
    ),
    intro: 'A bedtime snack: milk AND cookies.',
  ),
  m(
    32,
    'Baby Cot Please',
    F.rooms,
    [o(O.roomService, 1, 'babyCot')],
    seeds: MissionSeeds(
      stayers: [
        g('poppy_bear', t: T.family, ask: [I.babyCot]),
      ],
    ),
    intro: 'The Bear family needs a baby cot.',
  ),
  m(
    33,
    'Toys for Little Guests',
    F.rooms,
    [o(O.roomService, 1, 'toys')],
    seeds: MissionSeeds(
      stayers: [
        g('nino_mouse', t: T.family, ask: [I.toys]),
      ],
    ),
    intro: 'The little mice want toys to play with.',
  ),
  m(
    34,
    'Towels Times Two',
    F.rooms,
    [o(O.roomService, 1, 'towel')],
    seeds: MissionSeeds(
      stayers: [
        g('ruby_fox', ask: [I.towel, I.towel]),
      ],
    ),
    intro: 'Ruby needs TWO towels. Count them!',
  ),
  m(
    35,
    'Room Service Star',
    F.rooms,
    [o(O.roomService, 4)],
    seeds: MissionSeeds(
      stayers: [
        g('coco_cat', ask: [I.water]),
        g('leo_lion', ask: [I.juice]),
        g('kiki_penguin', ask: [I.sandwich]),
        g('tutu_turtle', ask: [I.blanket]),
      ],
    ),
    intro: 'Four requests! You are a room-service star.',
  ),
  // ---------------- 36–50 Restaurant & Pool ----------------
  m(
    36,
    'Pancake Morning',
    F.restaurant,
    [o(O.cook, 1, 'pancakes'), o(O.serve)],
    seeds: const MissionSeeds(diners: [I.pancakes]),
    tutorial: 'restaurant',
    intro: 'Cook pancakes and serve them at the table.',
  ),
  m(
    37,
    'Table Service',
    F.restaurant,
    [o(O.serve, 2)],
    seeds: const MissionSeeds(diners: [I.eggs, I.juice]),
    intro: 'Two hungry guests are waiting.',
  ),
  m(
    38,
    'Tidy Tables',
    F.restaurant,
    [o(O.clearTable, 2)],
    seeds: const MissionSeeds(dirtyTables: 2),
    intro: 'Clear the plates from two tables.',
  ),
  m(
    39,
    'Fill the Buffet',
    F.restaurant,
    [o(O.refillBuffet, 3)],
    seeds: const MissionSeeds(emptyBuffet: [I.bread, I.fruit, I.cereal]),
    intro: 'The buffet is empty! Fill it up.',
  ),
  m(
    40,
    'Wash Up',
    F.restaurant,
    [o(O.washDishes, 3)],
    seeds: const MissionSeeds(dirtyDishes: 3),
    intro: 'Scrub-a-dub! Wash three plates.',
  ),
  m(
    41,
    'Pool Towels',
    F.pool,
    [o(O.chore, 1, 'pool:pool_towels')],
    tutorial: 'pool',
    intro: 'The pool is open! Put towels on the loungers.',
  ),
  m(42, 'Splash Helpers', F.pool, [
    o(O.chore, 1, 'pool:floaties'),
  ], intro: 'Give floaties to the little swimmers.'),
  m(43, 'Lounger Line-Up', F.pool, [
    o(O.chore, 1, 'pool:loungers'),
  ], intro: 'Straighten all the sun loungers.'),
  m(44, 'Toy Tidy at the Pool', F.pool, [
    o(O.chore, 1, 'pool:pool_toys'),
  ], intro: 'Pool toys go back in the basket.'),
  m(45, 'Poolside Drinks', F.pool, [
    o(O.chore, 1, 'pool:pool_drinks'),
  ], intro: 'Bring cool drinks to the guests.'),
  m(
    46,
    'Spa Towels',
    F.spa,
    [o(O.chore, 1, 'spa:spa_towels')],
    tutorial: 'spa',
    intro: 'The spa is open! Stack soft towels.',
  ),
  m(47, 'Slippers in a Row', F.spa, [
    o(O.chore, 1, 'spa:slippers'),
  ], intro: 'Line up the cozy slippers.'),
  m(
    48,
    'Calm Relax Room',
    F.spa,
    [o(O.chore, 1, 'spa:massage_room')],
    intro: 'Get the relax room ready with towels and music.',
  ),
  m(
    49,
    'Playroom Tidy',
    F.playroom,
    [o(O.chore, 1, 'playroom:organize_toys')],
    tutorial: 'playroom',
    intro: 'The playroom is open! Put toys on the shelf.',
  ),
  m(
    50,
    'Recreation Day',
    F.pool,
    [o(O.chore, 1, 'pool'), o(O.chore, 1, 'spa'), o(O.chore, 1, 'playroom')],
    intro: 'One job at the pool, the spa and the playroom.',
  ),
  // ---------------- 51–65 Hotel Operations ----------------
  m(
    51,
    'Checkout Morning',
    F.lobby,
    [o(O.checkout, 2)],
    seeds: MissionSeeds(departing: [g('coco_cat'), g('leo_lion')]),
    intro: 'Two guests are going home today.',
  ),
  m(
    52,
    'Double Clean',
    F.rooms,
    [o(O.cleanRoom, 2)],
    seeds: const MissionSeeds(dirtyRooms: [null, null]),
    intro: 'Make two rooms sparkle again.',
  ),
  m(
    53,
    'Hire a Helper',
    F.lobby,
    [o(O.hire)],
    tutorial: 'staff',
    intro: 'Daisy the Sheep wants to help. Hire her!',
  ),
  m(
    54,
    'Helper to Work',
    F.lobby,
    [o(O.assign)],
    staff: [StaffRole.housekeeper],
    intro: 'Give your helper a job.',
  ),
  m(
    55,
    'Luggage Rush',
    F.lobby,
    [o(O.luggage, 4)],
    seeds: MissionSeeds(
      arrivals: [
        g('ruby_fox', t: T.couple, bags: _two),
        g('kiki_penguin', t: T.couple, bags: _two),
      ],
    ),
    intro: 'Lots of suitcases! Load the trolley.',
  ),
  m(
    56,
    'Laundry Day',
    F.laundry,
    [o(O.laundryFold, 6)],
    seeds: const MissionSeeds(dirtyTowels: 4, dirtySheets: 2),
    intro: 'Wash and fold towels and sheets.',
  ),
  m(
    57,
    'Drippy Tap',
    F.workshop,
    [o(O.fix, 1, 'leakyTap')],
    seeds: const MissionSeeds(issues: [IssueKind.leakyTap]),
    tutorial: 'workshop',
    intro: 'Drip, drip! Fix the tap with the spanner.',
  ),
  m(
    58,
    'Light Bulb Swap',
    F.workshop,
    [o(O.fix, 1, 'bulb')],
    seeds: const MissionSeeds(issues: [IssueKind.bulb]),
    intro: 'A lamp went dark. Put in a new bulb.',
  ),
  m(
    59,
    'Upgrade the Reception',
    F.lobby,
    [o(O.upgrade, 1, 'reception')],
    tutorial: 'upgrade',
    intro: 'Make the reception desk even prettier.',
  ),
  m(60, 'Bigger Restaurant', F.restaurant, [
    o(O.upgrade, 1, 'restaurant'),
  ], intro: 'Upgrade the restaurant.'),
  m(
    61,
    'Comfier Rooms',
    F.rooms,
    [o(O.upgrade, 1, 'guestRooms')],
    intro: 'Upgrade the guest rooms. A new floor opens too!',
  ),
  m(
    62,
    'Garden Glow',
    F.garden,
    [o(O.chore, 1, 'garden:water_plants')],
    tutorial: 'garden',
    intro: 'The garden is open! Water the flowers.',
  ),
  m(
    63,
    'Squeaky Door',
    F.workshop,
    [o(O.fix, 1, 'squeakyDoor')],
    seeds: const MissionSeeds(issues: [IssueKind.squeakyDoor]),
    intro: 'Eek-eek! A little oil will help.',
  ),
  m(
    64,
    'Window Wash',
    F.workshop,
    [o(O.fix, 1, 'dirtyWindow')],
    seeds: const MissionSeeds(issues: [IssueKind.dirtyWindow]),
    intro: 'Make the window shine.',
  ),
  m(
    65,
    'Many Requests',
    F.rooms,
    [o(O.roomService, 3), o(O.serve)],
    seeds: MissionSeeds(
      stayers: [
        g('milo_panda', ask: [I.water]),
        g('bella_bunny', ask: [I.towel]),
        g('ollie_puppy', ask: [I.cookies]),
      ],
      diners: const [I.juice],
    ),
    intro: 'Requests upstairs AND a diner downstairs.',
  ),
  // ---------------- 66–80 Resort Management ----------------
  m(
    66,
    'Rooftop Opening',
    F.rooftop,
    [o(O.chore, 1, 'rooftop:decorate_tables')],
    tutorial: 'rooftop',
    intro: 'The rooftop terrace is open! Decorate the tables.',
  ),
  m(
    67,
    'Family Suites',
    F.lobby,
    [o(O.checkIn, 2, 'family')],
    seeds: MissionSeeds(
      arrivals: [
        g('poppy_bear', t: T.family),
        g('nino_mouse', t: T.family),
      ],
    ),
    intro: 'Two families need family rooms.',
  ),
  m(
    68,
    'Spa Grand Opening',
    F.spa,
    [o(O.upgrade, 1, 'spa'), o(O.chore, 1, 'spa:candles')],
    intro: 'Upgrade the spa and light the calm lights.',
  ),
  m(69, 'Bigger Pool', F.pool, [
    o(O.upgrade, 1, 'pool'),
    o(O.chore, 1, 'pool:umbrellas'),
  ], intro: 'Upgrade the pool and put up umbrellas.'),
  m(70, 'Birthday Party', F.rooftop, [
    o(O.chore, 1, 'rooftop:birthday_party'),
  ], intro: 'Balloons, a garland and a cake!'),
  m(
    71,
    'Many Families',
    F.lobby,
    [o(O.checkIn, 2, 'family'), o(O.luggage, 6)],
    seeds: MissionSeeds(
      arrivals: [
        g('bella_bunny', t: T.family),
        g('ruby_fox', t: T.family),
      ],
    ),
    intro: 'Two families and six bags!',
  ),
  m(
    72,
    'VIP Arrival',
    F.lobby,
    [o(O.checkIn, 1, 'vip'), o(O.chore, 1, 'lobby:welcome_drinks')],
    seeds: MissionSeeds(
      arrivals: [g('leo_lion', t: T.vip, room: R.vipSuite, req: true)],
    ),
    intro: 'A very important guest! Give Leo the VIP suite.',
  ),
  m(
    73,
    'Honeymoon Suite',
    F.lobby,
    [o(O.checkIn, 1, 'honeymoon'), o(O.roomService, 1, 'fruitBasket')],
    seeds: MissionSeeds(
      arrivals: [
        g(
          'coco_cat',
          t: T.couple,
          room: R.honeymoon,
          req: true,
          ask: [I.fruitBasket],
        ),
      ],
    ),
    intro: 'A special couple wants the honeymoon suite.',
  ),
  m(74, 'Garden Party', F.garden, [
    o(O.chore, 1, 'garden:decorate_garden'),
    o(O.chore, 1, 'garden:arrange_flowers'),
  ], intro: 'Lanterns and flowers for a garden party.'),
  m(
    75,
    'Busy Checkout Day',
    F.lobby,
    [o(O.checkout, 3)],
    seeds: MissionSeeds(
      departing: [g('kiki_penguin'), g('tutu_turtle'), g('nino_mouse')],
    ),
    intro: 'Three goodbyes today.',
  ),
  m(76, 'Renovate the Floors', F.rooms, [
    o(O.upgrade, 1, 'furniture'),
  ], intro: 'New furniture for every floor.'),
  m(
    77,
    "Kids' Theme Room",
    F.rooms,
    [o(O.cleanRoom, 1, 'kidsTheme'), o(O.decorate, 2)],
    seeds: const MissionSeeds(dirtyRooms: [R.kidsTheme]),
    intro: "Clean and decorate the kids' room.",
  ),
  m(
    78,
    'Playroom Party',
    F.playroom,
    [o(O.chore, 1, 'playroom:ball_pit'), o(O.chore, 1, 'playroom:help_play')],
    intro: 'Fill the ball pit and play with the kids.',
  ),
  m(
    79,
    'Elevator Check',
    F.workshop,
    [o(O.fix, 1, 'elevator')],
    seeds: const MissionSeeds(issues: [IssueKind.elevator]),
    intro: 'The elevator buttons need a check.',
  ),
  m(80, 'Resort Ready', F.pool, [
    o(O.chore, 1, 'pool'),
    o(O.chore, 1, 'spa'),
    o(O.chore, 1, 'garden'),
    o(O.chore, 1, 'rooftop'),
  ], intro: 'Get the whole resort ready.'),
  // ---------------- 81–100 Hotel Manager ----------------
  m(
    81,
    'Up and Down the Floors',
    F.lobby,
    [o(O.checkIn, 3), o(O.luggage, 3)],
    seeds: MissionSeeds(
      arrivals: [
        g(
          'milo_panda',
          t: T.couple,
          room: R.deluxe,
          req: true,
          bags: const [LuggageKind.suitcase],
        ),
        g(
          'bella_bunny',
          t: T.couple,
          room: R.gardenView,
          req: true,
          bags: const [LuggageKind.suitcase],
        ),
        g(
          'poppy_bear',
          t: T.couple,
          room: R.vipSuite,
          req: true,
          bags: const [LuggageKind.suitcase],
        ),
      ],
    ),
    intro: 'Guests for floor 2 and floor 3!',
  ),
  m(
    82,
    'Arrival Wave',
    F.lobby,
    [o(O.checkIn, 4)],
    seeds: MissionSeeds(
      arrivals: [
        g('coco_cat'),
        g('ollie_puppy'),
        g('ruby_fox'),
        g('kiki_penguin'),
      ],
    ),
    intro: 'Four guests at once. Take your time!',
  ),
  m(
    83,
    'Every Kind of Room',
    F.rooms,
    [o(O.cleanRoom, 3)],
    seeds: const MissionSeeds(dirtyRooms: [R.deluxe, R.twin, R.gardenView]),
    intro: 'Clean a deluxe, a twin and a garden-view room.',
  ),
  m(
    84,
    'Whole Hotel Sparkle',
    F.rooms,
    [o(O.cleanRoom, 4)],
    seeds: const MissionSeeds(dirtyRooms: [null, null, null, null]),
    intro: 'Four rooms to make sparkle.',
  ),
  m(
    85,
    'Department Tour',
    F.restaurant,
    [o(O.serve), o(O.chore, 1, 'pool'), o(O.laundryFold, 2), o(O.fix)],
    seeds: const MissionSeeds(
      diners: [I.bread],
      dirtyTowels: 2,
      issues: [IssueKind.bulb],
    ),
    intro: 'Visit the restaurant, pool, laundry and workshop.',
  ),
  m(
    86,
    'Team Captain',
    F.lobby,
    [o(O.assign, 3)],
    staff: [StaffRole.housekeeper],
    intro: 'Give your helpers three jobs.',
  ),
  m(
    87,
    'Kitchen and Corridors',
    F.restaurant,
    [o(O.cook, 2), o(O.roomService, 2)],
    seeds: MissionSeeds(
      stayers: [
        g('leo_lion', ask: [I.juice]),
        g('tutu_turtle', ask: [I.sandwich]),
      ],
    ),
    intro: 'Cook two things and carry them upstairs.',
  ),
  m(88, 'Spa Day Deluxe', F.spa, [
    o(O.chore, 2, 'spa'),
  ], intro: 'Two spa jobs for a perfect spa day.'),
  m(89, 'Garden Upgrade', F.garden, [
    o(O.upgrade, 1, 'garden'),
  ], intro: 'Make the garden even lovelier.'),
  m(
    90,
    'Holiday Feast',
    F.restaurant,
    [o(O.serve, 4), o(O.refillBuffet, 2)],
    seeds: const MissionSeeds(
      diners: [I.pancakes, I.juice, I.eggs, I.cereal],
      emptyBuffet: [I.bread, I.cookies],
    ),
    intro: 'A big holiday feast for everyone.',
  ),
  m(91, 'A Grand Entrance', F.lobby, [
    o(O.upgrade, 1, 'exterior'),
  ], intro: 'Make the outside of the hotel beautiful.'),
  m(92, 'Pool Party', F.pool, [
    o(O.chore, 1, 'pool:pool_toys'),
    o(O.chore, 1, 'pool:pool_drinks'),
    o(O.chore, 1, 'pool:skim_pool'),
  ], intro: 'Toys, drinks and a sparkling pool.'),
  m(
    93,
    'Laundry Mountain',
    F.laundry,
    [o(O.laundryFold, 8)],
    seeds: const MissionSeeds(dirtyTowels: 5, dirtySheets: 3),
    intro: 'A mountain of laundry! Fold eight things.',
  ),
  m(
    94,
    'Fix-It Day',
    F.workshop,
    [o(O.fix, 3)],
    seeds: const MissionSeeds(
      issues: [IssueKind.leakyTap, IssueKind.squeakyDoor, IssueKind.plants],
    ),
    intro: 'Three little fixes around the hotel.',
  ),
  m(
    95,
    'Grand Checkout',
    F.lobby,
    [o(O.checkout, 3), o(O.cleanRoom, 3)],
    seeds: MissionSeeds(
      departing: [g('milo_panda'), g('bella_bunny'), g('coco_cat')],
    ),
    intro: 'Say goodbye, then clean their rooms.',
  ),
  m(
    96,
    'Big Family Reunion',
    F.lobby,
    [o(O.checkIn, 2, 'family'), o(O.luggage, 6), o(O.roomService, 2)],
    seeds: MissionSeeds(
      arrivals: [
        g('milo_panda', t: T.family, ask: [I.juice]),
        g('poppy_bear', t: T.family, ask: [I.toys]),
      ],
    ),
    intro: 'Two big families come to visit.',
  ),
  m(
    97,
    'Royal Treatment',
    F.lobby,
    [
      o(O.checkIn, 1, 'vip'),
      o(O.roomService, 1, 'breakfastTray'),
      o(O.chore, 1, 'spa'),
    ],
    seeds: MissionSeeds(
      arrivals: [
        g(
          'kiki_penguin',
          t: T.vip,
          room: R.vipSuite,
          req: true,
          ask: [I.breakfastTray],
        ),
      ],
    ),
    intro: 'Royal treatment for our VIP guest.',
  ),
  m(
    98,
    'Vacation Festival',
    F.rooftop,
    [
      o(O.chore, 1, 'rooftop:birthday_party'),
      o(O.serve, 2),
      o(O.chore, 1, 'garden'),
    ],
    seeds: const MissionSeeds(diners: [I.cookies, I.juice]),
    intro: 'A festival on the rooftop and in the garden!',
  ),
  m(
    99,
    'Five-Star Service',
    F.lobby,
    [o(O.happyCheckout, 3)],
    seeds: MissionSeeds(
      departing: [g('ruby_fox'), g('leo_lion'), g('nino_mouse')],
    ),
    intro: 'Three very happy goodbyes.',
  ),
  m(
    100,
    'Hotel Excellence',
    F.lobby,
    [o(O.cleanRoom, 2), o(O.roomService, 2), o(O.chore, 2), o(O.checkout, 2)],
    seeds: MissionSeeds(
      dirtyRooms: const [null, null],
      stayers: [
        g('ollie_puppy', ask: [I.water]),
        g('tutu_turtle', ask: [I.blanket]),
      ],
      departing: [g('kiki_penguin'), g('poppy_bear')],
    ),
    intro: 'Show everything you learned. You are a hotel star!',
  ),
];

// ---------------------------------------------------------------------------
// Holiday Story chapters (sequential objectives + narration)
// ---------------------------------------------------------------------------
HotelMission story(
  int n,
  String title,
  FacilityId loc,
  int requires,
  List<Objective> objectives,
  List<String> lines, {
  MissionSeeds seeds = const MissionSeeds(),
}) => HotelMission(
  missionId: 's$n',
  number: n,
  title: title,
  location: loc,
  objectives: objectives,
  seeds: seeds,
  sequential: true,
  story: lines,
  kind: MissionKind.story,
  requiresMissions: requires,
  reward: const Reward(coins: 40, stars: 3, reputation: 2),
);

final List<HotelMission> storyMissions = [
  story(
    1,
    'The Panda Family Arrives',
    F.lobby,
    40,
    [
      o(O.greet),
      o(O.checkIn, 1, 'family'),
      o(O.luggage, 3),
      o(O.roomService, 1, 'juice'),
      o(O.chore, 1, 'pool:pool_towels'),
      o(O.serve),
      o(O.night),
      o(O.checkout),
    ],
    [
      'Ding-ding! The Panda family has arrived for their holiday.',
      'They need a big family room for Milo, Mei and little Bao.',
      'Bao is thirsty after the trip. Fresh juice, please!',
      "Time for a swim! Let's put towels by the pool.",
      'Dinner time in the restaurant.',
      'Good night, Pandas. Sleep tight!',
      'What a lovely holiday. Time to wave goodbye!',
    ],
    seeds: MissionSeeds(
      arrivals: [
        g('milo_panda', t: T.family, nights: 1, ask: [I.juice]),
      ],
      diners: const [I.pancakes],
    ),
  ),
  story(
    2,
    "Bella's Birthday Surprise",
    F.rooftop,
    65,
    [
      o(O.checkIn),
      o(O.chore, 1, 'rooftop:birthday_party'),
      o(O.chore, 1, 'rooftop:party_food'),
      o(O.roomService, 1, 'fruitBasket'),
    ],
    [
      "Shh! It's Bella's birthday tomorrow.",
      'Decorate the rooftop with balloons and cake.',
      'Add yummy party food.',
      'And a birthday fruit basket for her room!',
    ],
    seeds: MissionSeeds(
      arrivals: [
        g('bella_bunny', t: T.family, ask: [I.fruitBasket]),
      ],
    ),
  ),
  story(
    3,
    "Kiki's Snowy Holiday",
    F.spa,
    45,
    [
      o(O.checkIn),
      o(O.luggage),
      o(O.chore, 1, 'spa:foot_spa'),
      o(O.roomService, 1, 'blanket'),
      o(O.night),
      o(O.checkout),
    ],
    [
      'Kiki waddled in from the snow. Brrr!',
      'A warm foot bath at the spa will help.',
      'And a cozy blanket for bedtime.',
    ],
    seeds: MissionSeeds(
      arrivals: [
        g('kiki_penguin', nights: 1, ask: [I.blanket]),
      ],
    ),
  ),
  story(
    4,
    "Leo's Lost Teddy",
    F.playroom,
    48,
    [
      o(O.chore, 1, 'playroom:organize_toys'),
      o(O.roomService, 1, 'toys'),
      o(O.chore, 1, 'playroom:help_play'),
    ],
    [
      "Oh no! Leo can't find his teddy.",
      "Let's tidy the playroom shelves and look.",
      'Found it! Bring the toys to his room.',
      'Now play together in the playroom!',
    ],
    seeds: MissionSeeds(
      stayers: [
        g('leo_lion', ask: [I.toys]),
      ],
    ),
  ),
  story(
    5,
    "The Mouse Twins' Pool Day",
    F.pool,
    40,
    [
      o(O.checkIn),
      o(O.luggage, 3),
      o(O.chore, 1, 'pool:floaties'),
      o(O.chore, 1, 'pool:pool_toys'),
      o(O.roomService, 1, 'towel'),
    ],
    [
      'The mouse twins love swimming!',
      'Floaties first: safety first.',
      'After the pool, toys go back in the basket.',
      'Two dry towels for two wet mice!',
    ],
    seeds: MissionSeeds(
      arrivals: [
        g('nino_mouse', t: T.family, ask: [I.towel, I.towel]),
      ],
    ),
  ),
  story(
    6,
    "Grandma Tutu's Garden",
    F.garden,
    61,
    [
      o(O.checkIn),
      o(O.chore, 1, 'garden:water_plants'),
      o(O.chore, 1, 'garden:arrange_flowers'),
      o(O.roomService, 1, 'tea'),
    ],
    [
      'Grandma Tutu loves flowers.',
      'Water the garden for her.',
      'Pick flowers and put them in pots.',
      'A warm cup of tea to finish.',
    ],
    seeds: MissionSeeds(
      arrivals: [
        g('tutu_turtle', ask: [I.tea]),
      ],
    ),
  ),
  story(
    7,
    "Ruby's Rainy Day",
    F.playroom,
    48,
    [
      o(O.roomService, 1, 'cookies'),
      o(O.chore, 1, 'playroom:arrange_books'),
      o(O.cook, 1, 'pancakes'),
      o(O.serve),
    ],
    [
      "Pitter-patter, it's raining. Ruby is bored.",
      'Cookies cheer everyone up!',
      'Find some storybooks in the playroom.',
      'Pancake lunch to finish the rainy day.',
    ],
    seeds: MissionSeeds(
      stayers: [
        g('ruby_fox', ask: [I.cookies]),
      ],
      diners: const [I.pancakes],
    ),
  ),
  story(
    8,
    'Ollie Learns to Fold',
    F.laundry,
    16,
    [o(O.collectLinen, 2), o(O.laundryFold, 3), o(O.towels), o(O.cleanRoom)],
    [
      'Ollie wants to help the housekeepers!',
      'First, collect the used towels.',
      'Wash, dry and fold them.',
      'Then hang fresh towels and finish the room.',
    ],
    seeds: const MissionSeeds(dirtyRooms: [null], dirtyTowels: 1),
  ),
  story(
    9,
    "Coco's Fancy Dinner",
    F.restaurant,
    21,
    [
      o(O.cook, 1, 'sandwich'),
      o(O.cook, 1, 'juice'),
      o(O.serve, 2),
      o(O.clearTable),
      o(O.washDishes),
    ],
    [
      'Coco is having a fancy dinner with a friend.',
      'Make a sandwich and fresh juice.',
      'Serve them with a smile.',
      'Then clear up and wash the plates.',
    ],
    seeds: const MissionSeeds(diners: [I.sandwich, I.juice]),
  ),
  story(
    10,
    "Poppy's Big Goodbye",
    F.lobby,
    10,
    [o(O.checkout), o(O.cleanRoom)],
    [
      'The Bear family had the best holiday.',
      'Take back their key and say goodbye.',
      'Now get their room ready for the next guests.',
    ],
    seeds: MissionSeeds(departing: [g('poppy_bear', t: T.family)]),
  ),
];

// ---------------------------------------------------------------------------
// Optional challenges (forgiving, optional relaxed timer)
// ---------------------------------------------------------------------------
HotelMission challenge(
  int n,
  String title,
  FacilityId loc,
  int requires,
  List<Objective> objectives, {
  MissionSeeds seeds = const MissionSeeds(),
  String intro = '',
}) => HotelMission(
  missionId: 'c$n',
  intro: intro,
  number: n,
  title: title,
  location: loc,
  objectives: objectives,
  seeds: seeds,
  kind: MissionKind.challenge,
  requiresMissions: requires,
  reward: const Reward(coins: 25, stars: 1, reputation: 1),
);

final List<HotelMission> challengeMissions = [
  challenge(
    1,
    'Clean Three Rooms',
    F.rooms,
    18,
    [o(O.cleanRoom, 3)],
    intro: 'Three rooms need a tidy. How quickly can you make them sparkle?',
    seeds: const MissionSeeds(dirtyRooms: [null, null, null]),
  ),
  challenge(
    2,
    'Two Check-Ins',
    F.lobby,
    8,
    [o(O.checkIn, 2)],
    intro: 'Two friends are at the desk. Welcome them both!',
    seeds: MissionSeeds(arrivals: [g('ollie_puppy'), g('ruby_fox')]),
  ),
  challenge(
    3,
    'Four Deliveries',
    F.rooms,
    35,
    [o(O.roomService, 4)],
    intro:
        'Four guests are asking for something. Fill the trolley and deliver!',
    seeds: MissionSeeds(
      stayers: [
        g('coco_cat', ask: [I.water]),
        g('leo_lion', ask: [I.milk]),
        g('kiki_penguin', ask: [I.blanket]),
        g('nino_mouse', ask: [I.extraPillow]),
      ],
    ),
  ),
  challenge(
    4,
    'Laundry Sprint',
    F.laundry,
    17,
    [o(O.laundryFold, 6)],
    intro: 'A big pile of towels! Wash, dry and fold them all.',
    seeds: const MissionSeeds(dirtyTowels: 6),
  ),
  challenge(5, 'Pool Prep', F.pool, 44, [
    o(O.chore, 2, 'pool'),
  ], intro: 'Get the pool ready for a sunny splash day.'),
  challenge(
    6,
    'Breakfast Rush',
    F.restaurant,
    37,
    [o(O.serve, 3)],
    intro: 'Hungry guests! Cook and serve three breakfasts.',
    seeds: const MissionSeeds(diners: [I.juice, I.eggs, I.bread]),
  ),
  challenge(
    7,
    'Fix-It Race',
    F.workshop,
    58,
    [o(O.fix, 2)],
    intro: 'A light and a squeaky door need fixing. Grab your tools!',
    seeds: const MissionSeeds(issues: [IssueKind.bulb, IssueKind.squeakyDoor]),
  ),
  challenge(
    8,
    'Happy Goodbyes',
    F.lobby,
    51,
    [o(O.happyCheckout, 2)],
    intro: 'Two guests are going home. Give them a happy goodbye!',
    seeds: MissionSeeds(departing: [g('tutu_turtle'), g('bella_bunny')]),
  ),
];

final Map<String, HotelMission> allMissions = {
  for (final x in [...campaignMissions, ...storyMissions, ...challengeMissions])
    x.missionId: x,
};

HotelMission? missionById(String? id) => id == null ? null : allMissions[id];
