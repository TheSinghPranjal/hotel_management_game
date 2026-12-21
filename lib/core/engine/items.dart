import 'enums.dart';

enum ItemSource { linen, pantry, kitchen, other }

const Set<ItemType> linenItems = {
  ItemType.towel,
  ItemType.sheet,
  ItemType.soap,
  ItemType.toiletPaper,
};

/// Pantry items are always in stock (the storage room refills itself).
const Set<ItemType> pantryItems = {
  ItemType.water,
  ItemType.milk,
  ItemType.cookies,
  ItemType.fruit,
  ItemType.extraPillow,
  ItemType.blanket,
  ItemType.babyCot,
  ItemType.toys,
};

/// Dishes are cooked in the kitchen and stored in `RestaurantState.prepared`.
const Set<ItemType> kitchenItems = {
  ItemType.juice,
  ItemType.sandwich,
  ItemType.fruitBasket,
  ItemType.breakfastTray,
  ItemType.pancakes,
  ItemType.eggs,
  ItemType.bread,
  ItemType.cereal,
  ItemType.coffee,
  ItemType.tea,
};

/// Items a guest may ask room service for.
const List<ItemType> roomServiceItems = [
  ItemType.water,
  ItemType.juice,
  ItemType.milk,
  ItemType.sandwich,
  ItemType.fruitBasket,
  ItemType.breakfastTray,
  ItemType.extraPillow,
  ItemType.blanket,
  ItemType.towel,
  ItemType.soap,
  ItemType.babyCot,
  ItemType.toys,
  ItemType.cookies,
];

ItemSource itemSource(ItemType t) {
  if (linenItems.contains(t)) return ItemSource.linen;
  if (pantryItems.contains(t)) return ItemSource.pantry;
  if (kitchenItems.contains(t)) return ItemSource.kitchen;
  return ItemSource.other;
}

const Map<ItemType, String> _labels = {
  ItemType.toiletPaper: 'Toilet paper',
  ItemType.dirtyTowel: 'Used towel',
  ItemType.dirtySheet: 'Used sheet',
  ItemType.extraPillow: 'Extra pillow',
  ItemType.babyCot: 'Baby cot',
  ItemType.fruitBasket: 'Fruit basket',
  ItemType.breakfastTray: 'Breakfast tray',
  ItemType.poolToy: 'Pool toy',
  ItemType.spaOil: 'Spa lotion',
  ItemType.musicBox: 'Music',
  ItemType.wateringCan: 'Watering can',
  ItemType.oilCan: 'Oil can',
  ItemType.soapBottle: 'Soap bottle',
  ItemType.teaBag: 'Tea bag',
  ItemType.coffeeMachine: 'Coffee machine',
  ItemType.giftBasket: 'Welcome gift',
  ItemType.toiletryBox: 'Toiletry box',
  ItemType.footBath: 'Foot bath',
  ItemType.dirtyPlate: 'Dirty plate',
  ItemType.bread: 'Toast',
};

String itemLabel(ItemType t) {
  final l = _labels[t];
  if (l != null) return l;
  final n = t.name;
  return n[0].toUpperCase() + n.substring(1);
}

String roomTypeLabel(RoomType t) => switch (t) {
  RoomType.standard => 'Standard',
  RoomType.twin => 'Twin',
  RoomType.family => 'Family',
  RoomType.deluxe => 'Deluxe',
  RoomType.vipSuite => 'VIP Suite',
  RoomType.honeymoon => 'Honeymoon',
  RoomType.kidsTheme => "Kids' Room",
  RoomType.gardenView => 'Garden View',
};

String facilityLabel(FacilityId f) => switch (f) {
  FacilityId.lobby => 'Lobby',
  FacilityId.rooms => 'Rooms',
  FacilityId.laundry => 'Laundry',
  FacilityId.restaurant => 'Restaurant',
  FacilityId.pool => 'Pool',
  FacilityId.spa => 'Spa',
  FacilityId.playroom => 'Playroom',
  FacilityId.workshop => 'Workshop',
  FacilityId.garden => 'Garden',
  FacilityId.rooftop => 'Rooftop',
};

String hintText(Hint h) => switch (h) {
  Hint.roomNotReady => "That room isn't ready yet. Pick a sparkly one!",
  Hint.occupied => 'Someone is already staying there.',
  Hint.wrongRoomType => 'They asked for a different kind of room.',
  Hint.roomTooSmall => "That room is too small for everyone.",
  Hint.alreadyCheckedIn => 'This guest already has a room.',
  Hint.notGreeted => 'Say hello first! Tap the guest.',
  Hint.noRoomAssigned => 'Choose a room first.',
  Hint.noKey => 'We need the room key back first.',
  Hint.wrongGuest => "That's not this guest's key.",
  Hint.wrongRoom => 'Oops, not this door. Look for the glowing one!',
  Hint.missingItems => 'Something is missing on the trolley.',
  Hint.noRequest => 'Nobody here asked for that.',
  Hint.trolleyEmpty => 'The trolley is empty.',
  Hint.trolleyFull => 'The trolley is full!',
  Hint.needTowels => 'We need fresh towels! Visit the laundry.',
  Hint.needSheets => 'We need clean sheets! Visit the laundry.',
  Hint.needSoap => 'We need more soap! Restock in the laundry.',
  Hint.needToiletPaper => 'We need toilet paper! Restock in the laundry.',
  Hint.alreadyDone => 'Already done. Great job!',
  Hint.wrongItem => 'Hmm, try a different one.',
  Hint.wrongStep => 'Not yet! Try the glowing one.',
  Hint.notUnlocked => 'This opens later. Keep playing!',
  Hint.notEnoughCoins => 'We need a few more coins.',
  Hint.notEnoughStars => 'We need a few more stars.',
  Hint.nothingToDo => 'All done here!',
  Hint.tableBusy => 'That table is busy.',
  Hint.wrongDish => 'They ordered something else.',
  Hint.notReadyYet => 'Not ready yet.',
  Hint.needDish => 'Cook it in the kitchen first!',
  Hint.maxLevel => 'Already the best it can be!',
  Hint.notFound => 'Hmm, where did that go?',
};
