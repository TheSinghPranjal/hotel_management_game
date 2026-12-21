// Shared vocabulary of the hotel engine. Pure Dart: no Flutter imports.

T enumByName<T extends Enum>(List<T> values, Object? name, T fallback) {
  if (name is! String) return fallback;
  for (final v in values) {
    if (v.name == name) return v;
  }
  return fallback;
}

T? enumByNameOrNull<T extends Enum>(List<T> values, Object? name) {
  if (name is! String) return null;
  for (final v in values) {
    if (v.name == name) return v;
  }
  return null;
}

enum RoomType {
  standard(2),
  twin(2),
  family(4),
  deluxe(2),
  vipSuite(4),
  honeymoon(2),
  kidsTheme(3),
  gardenView(2);

  const RoomType(this.capacity);
  final int capacity;
}

enum RoomState {
  locked,
  available,
  occupied,
  checkoutPending,
  needsCleaning,
  cleaning,
  inspection,
  ready,
  maintenance,
}

enum GuestType { single, couple, family, group, vip, visitor }

enum GuestStatus {
  waitingAtDesk,
  checkingIn,
  keyReceived,
  goingToRoom,
  inRoom,
  waitingCheckout,
  checkingOut,
  visiting,
  departed,
}

enum LuggageKind { suitcase, bag, familyTrunk, stroller, surfboard }

enum DeliveryState { withGuest, onTrolley, delivered, returned }

enum TaskType {
  checkIn,
  luggage,
  housekeeping,
  inspection,
  roomService,
  restaurantOrder,
  buffet,
  dishes,
  facilityChore,
  laundry,
  maintenance,
  checkout,
}

enum TaskStatus {
  pending,
  available,
  inProgress,
  paused,
  ready,
  completed,
  cancelled;

  bool get isOpen => this != completed && this != cancelled;
}

enum Department {
  reception,
  bellhop,
  housekeeping,
  kitchen,
  restaurant,
  pool,
  spa,
  playroom,
  laundry,
  maintenance,
  garden,
  events,
}

enum FacilityId {
  lobby,
  rooms,
  laundry,
  restaurant,
  pool,
  spa,
  playroom,
  workshop,
  garden,
  rooftop,
}

enum StaffRole {
  receptionist(Department.reception),
  bellhop(Department.bellhop),
  housekeeper(Department.housekeeping),
  chef(Department.kitchen),
  waiter(Department.restaurant),
  poolAttendant(Department.pool),
  maintenanceWorker(Department.maintenance);

  const StaffRole(this.homeDepartment);
  final Department homeDepartment;
}

enum IssueKind {
  leakyTap,
  bulb,
  brokenChair,
  dirtyWindow,
  soapDispenser,
  elevator,
  poolCleaning,
  plants,
  squeakyDoor,
}

enum TablePhase { empty, waiting, eating, dirty }

enum LaundryStage { idle, washing, washed, drying, dried }

enum UpgradeTarget {
  reception,
  guestRooms,
  beds,
  furniture,
  restaurant,
  kitchen,
  pool,
  spa,
  playroom,
  laundry,
  garden,
  exterior,
}

/// Every item the child can carry, drag, cook or deliver.
enum ItemType {
  // linen & toiletries (limited inventory)
  towel,
  sheet,
  soap,
  toiletPaper,
  dirtyTowel,
  dirtySheet,
  // pantry (unlimited)
  water,
  milk,
  cookies,
  fruit,
  extraPillow,
  blanket,
  babyCot,
  toys,
  // kitchen dishes (cooked)
  juice,
  sandwich,
  fruitBasket,
  breakfastTray,
  pancakes,
  eggs,
  bread,
  cereal,
  coffee,
  tea,
  // chore items
  floatie,
  poolToy,
  umbrella,
  slippers,
  spaOil,
  candle,
  musicBox,
  book,
  blocks,
  ball,
  crayons,
  flower,
  wateringCan,
  lantern,
  balloon,
  cake,
  garland,
  tablecloth,
  broom,
  cloth,
  sponge,
  footBath,
  // child-safe tools
  spanner,
  glue,
  oilCan,
  bulb,
  net,
  toolbox,
  soapBottle,
  // cooking ingredients & equipment
  batter,
  pan,
  syrup,
  plate,
  juicer,
  glass,
  filling,
  tray,
  toaster,
  bowl,
  basket,
  bow,
  cup,
  kettle,
  teaBag,
  coffeeMachine,
  egg,
  // misc
  rubbish,
  key,
  suitcase,
  giftBasket,
  toiletryBox,
  pillow,
  dirtyPlate,
}

enum Hint {
  roomNotReady,
  occupied,
  wrongRoomType,
  roomTooSmall,
  alreadyCheckedIn,
  notGreeted,
  noRoomAssigned,
  noKey,
  wrongGuest,
  wrongRoom,
  missingItems,
  noRequest,
  trolleyEmpty,
  trolleyFull,
  needTowels,
  needSheets,
  needSoap,
  needToiletPaper,
  alreadyDone,
  wrongItem,
  wrongStep,
  notUnlocked,
  notEnoughCoins,
  notEnoughStars,
  nothingToDo,
  tableBusy,
  wrongDish,
  notReadyYet,
  needDish,
  maxLevel,
  notFound,
}

enum GameEventType {
  guestArrived,
  greeted,
  viewRooms,
  roomAssigned,
  keyGiven,
  checkedIn,
  guided,
  luggageLoaded,
  luggageDelivered,
  requestCreated,
  roomServiceDelivered,
  itemLoaded,
  nightPassed,
  keyReturned,
  checkedOut,
  rubbishCollected,
  usedTowelCollected,
  bedMade,
  pillowPlaced,
  dusted,
  bathroomCleaned,
  towelsHung,
  toiletriesRefilled,
  giftPlaced,
  cleaningAction,
  roomCleaned,
  roomInspected,
  cookStep,
  dishCooked,
  dishServed,
  mealFinished,
  tableCleared,
  dishWashed,
  buffetRefilled,
  choreStep,
  choreDone,
  laundrySorted,
  washStarted,
  washDone,
  dryDone,
  laundryFolded,
  laundryShelved,
  issueReported,
  issueFixStep,
  issueFixed,
  staffHired,
  staffAssigned,
  upgradeBought,
  decorPlaced,
  propertyUnlocked,
  propertySwitched,
  gentleReset,
  missionStarted,
  missionCompleted,
  coinsEarned,
  starsEarned,
}
