# Entity Models

All models are immutable Dart classes with `copyWith`, `toJson` and `fromJson`. Ids are deterministic strings from `HotelState.nextId` (`g7`, `r101`, `l12`, `t40`…). Enums serialize by `name`.

## Guest
| Field | Type | Notes |
|---|---|---|
| guestId | String | |
| characterId | String | `milo_panda`, `bella_bunny`… (see `ASSET_BIBLE.md`) |
| guestType | `GuestType` | single, couple, family, group, vip, visitor |
| partySize | int | 1–4 |
| reservationId | String? | null for visitors |
| assignedRoomId | String? | written only by `ReceptionService` / `CheckoutService` |
| luggageIds | List<String> | |
| guestStatus | `GuestStatus` | see `CUSTOMER_LIFECYCLE.md` |
| serviceRequests | List<String> | task ids of room-service requests |
| satisfaction | int 0–100 | starts at 70 |
| nightsTotal / nightsStayed | int | stay progress = nightsStayed / nightsTotal |
| greeted, guided, hasKey, visitedFacility | bool | |
| missionId | String? | set when spawned by a mission |

## Reservation
`reservationId, guestId, roomType (RoomType?, null = any), roomTypeRequired (bool), guestCount, nights, requestedServices (List<ItemType>), specialRequest (String?), checkInStatus (pending|checkedIn), checkOutStatus (notDue|due|done)`.

## HotelRoom
`roomId, roomNumber, roomType, floorNumber, capacity, roomState (RoomState), cleanliness 0–100, maintenanceIssueId?, assignedGuestId?, keyHolderGuestId?, cleaning (CleaningChecklist?), suppliesStocked (bool), welcomeGift (bool)`.

`RoomState`: `locked, available, occupied, checkoutPending, needsCleaning, cleaning, inspection, ready, maintenance`.

## CleaningChecklist
`rubbishLeft, usedTowelsLeft, blanketPulled, pillowsPlaced (0–2), dustLeft, bathroomLeft, towelsHung, soapRefilled, toiletPaperPlaced, giftPlaced`.

## Luggage
`luggageId, guestId, kind (suitcase|bag|familyTrunk|stroller|surfboard), destinationRoomId?, deliveryState (withGuest|onTrolley|delivered|returned)`.

## HotelServiceTask
`taskId, taskType (TaskType), department (Department), guestId?, roomId?, facilityId?, requiredItems (Map<ItemType,int>), deliveredItems (Map<ItemType,int>), progress (0–1), status (TaskStatus), startTime (int tick), completionTime (int? tick), payload (String?, e.g. chore id or dish)`.

`TaskType`: checkIn, luggage, housekeeping, inspection, roomService, restaurantOrder, buffet, dishes, facilityChore, laundry, maintenance, checkout.
`TaskStatus`: pending, available, inProgress, paused, ready, completed, cancelled.
`Department`: reception, bellhop, housekeeping, kitchen, restaurant, pool, spa, playroom, laundry, maintenance, garden, events.

## StaffMember
`staffId, name, characterId, role (StaffRole), skillLevel 1–3, hired (bool), assignedDepartment (Department?), currentTaskId?, unlockAfterMissions (int), hireCost (int)`.

## FacilityState
`facilityId (FacilityId), unlocked, condition 0–100, activeChore (ChoreProgress?), choresDone (int)`.
`ChoreProgress`: `choreId, doneTargets (Set<int>), taskId`.

## MaintenanceIssue
`issueId, kind (IssueKind), roomId?, facilityId?, doneTargets (Set<int>), fixed (bool)`.

## RestaurantState
`tables (List<TableState>), buffet (Map<ItemType,int> 0–3), prepared (Map<ItemType,int>), dirtyDishes (int), cooking (CookingSession?)`.
`TableState`: `index, guestId?, order (ItemType?), phase (empty|waiting|eating|dirty)`.
`CookingSession`: `dish, stepIndex`.

## LaundryState
`dirtyTowels, dirtySheets, sortedTowels, sortedSheets, stage (idle|sorted|washing|washed|drying|dried), foldedWaiting (Map<ItemType,int>)`.

## Inventory
`Map<ItemType,int>` with clean linen and toiletries (towel, sheet, soap, toiletPaper) and pantry stock (water, milk, cookies, fruit, bread, cereal, extraPillow, blanket, babyCot, toys). Pantry stock is unlimited and refills automatically. Linen and toiletries are limited.

## Trolleys
`luggageTrolley: List<String> luggageIds`, `serviceTrolley: Map<ItemType,int>`.

## Decoration
`PlacedDecor { uid, itemId, variant (int colour index), x, y (0–1 relative) }`; `HotelState.decor: Map<String areaKey, List<PlacedDecor>>` where areaKey is a roomId or a facility id.

## HotelMission
`missionId, number, title, band, location (FacilityId), guestCount, objectives (List<Objective>), sequential (bool), seeds (MissionSeeds), requiredFacilities, requiredStaff (List<StaffRole>), requiredSupplies (Map<ItemType,int>), reward (Reward), unlockAfter (String? missionId), tutorial (TutorialKey?), story (List<String> narration)`.
`Objective { type (ObjectiveType), count, filter (String?) }`.
`MissionSeeds { arrivals, stayers, departing (List<GuestSpawn>), dirtyRooms (List<RoomType?>), diners (List<ItemType>), dirtyTables, dirtyDishes, emptyBuffet, issues (List<IssueKind>), dirtyLinen (towels, sheets) }`.

## HotelProgress (global)
`coins, stars, reputation (0–100), completedMissions (Set<String>), rewardedMissions (Set<String>), activeMissionId?, missionCounters (Map<String,int>), unlockedProperties (Set<String>), tutorialsSeen (Set<String>), challengeBest (Map<String,int>)`.
Derived: `hotelRating = 1 + reputation ~/ 25` (1–5), `missionsCompleted`, `unlockedFacilities`, `unlockedFloors`.

## GameState
`schemaVersion, progress, settings, activePropertyId, properties (Map<String, HotelState>)`.
