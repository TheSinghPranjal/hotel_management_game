# Hotel Service System

## Task manager (`HotelTaskManager`)
Each activity is an independent `HotelServiceTask` state machine. Many tasks can be open at once (check-ins, luggage, rooms, requests, chores, maintenance). The left rail lists the open tasks, and tapping one navigates to its area. Progress is stored in the domain state, so leaving a screen never loses it.

```mermaid
stateDiagram-v2
  [*] --> pending : created, prerequisites not met (e.g. luggage before key)
  [*] --> available
  pending --> available : prerequisite met
  available --> inProgress : first action
  inProgress --> paused : player leaves the area
  paused --> inProgress : player returns / acts
  inProgress --> ready : all work done, awaiting hand-over (trolley loaded, room awaiting inspection)
  ready --> completed : delivered / inspected
  inProgress --> completed
  available --> cancelled : guest departed / gentle reset
  completed --> [*]
```
`complete(taskId)` returns `Hint.alreadyDone` if the task is already completed or cancelled. Rewards are keyed on task completion, so they are never paid twice.

## Luggage (`LuggageService`)
1. After the key hand-over, suitcases stand beside the guest with a room-number tag.
2. Drag each suitcase onto the trolley: `load(luggageId)` (state `withGuest → onTrolley`). Several guests' bags can share the trolley.
3. Push the trolley to the corridor and tap a door: `deliver(roomId)`. Every trolley bag whose destination is that room becomes `delivered`. If none match, the result is `Hint.wrongRoom` and nothing changes.
4. Delivery is idempotent: delivering already-delivered luggage is refused with `alreadyDone`.
Kinds: suitcase, bag, family trunk, stroller, surfboard ("special luggage").

## Room service (`RoomServiceManager`)
* A request is a task with `requiredItems` (e.g. `{towel: 2}`), linked to a guest and their room. A speech bubble shows the item pictures.
* Pantry items (water, milk, cookies, fruit, extra pillow, blanket, towel, soap, baby cot, toys) are picked from storage shelves. Towels and soap use the limited linen inventory.
* Kitchen items (juice, sandwich, pancakes, eggs, breakfast tray, fruit basket, coffee, tea, cereal, bread) come from `restaurant.prepared`. If none are ready, the shelf shows a "Cook it!" shortcut to the kitchen.
* `loadItem(item)` moves stock into the service trolley, and `unloadItem` returns it.
* `deliver(roomId)` requires a guest in that room with an open request that the trolley fully covers (item **and** quantity). Otherwise it returns `wrongRoom`, `missingItems` or `noRequest`. Delivered items leave the trolley, the task completes, satisfaction +8 and coins +3.

## Restaurant (`RestaurantService`)
* 4 tables. Diners are hotel guests or day visitors. Each morning (Good night) up to two diners are seated, and missions may seat specific diners.
* **Cooking**: `startCooking(dish)` then `cookStep(choice)` per recipe step (2–4 steps). A wrong choice gives `Hint.wrongStep` and keeps the progress. The final step adds the dish to `prepared`.

| Dish | Steps |
|---|---|
| Pancakes | batter → pan → syrup → plate |
| Juice | fruit → juicer → glass |
| Sandwich | bread → filling → close → plate |
| Eggs | egg → pan → plate |
| Breakfast tray | tray → toast → fruit → juice |
| Fruit basket | basket → fruit → bow |
| Toast (bread) | bread → toaster → plate |
| Cereal | bowl → cereal → milk |
| Cookies | plate → cookies |
| Tea | cup → kettle → tea bag |
| Coffee (adult guests) | cup → coffee machine |
* **Serving**: drag a prepared dish to the table. `serve(tableIndex, dish)` must match the order. The diner eats (animation), then `finishMeal` leaves dirty plates.
* **Clear** dirty table → `dirtyDishes +1`; **wash** at sink → `washDish` (tap scrub).
* **Buffet**: 4 trays (bread, fruit, cereal, cookies) with level 0–3, consumed each morning. Drag a matching food from the pantry to refill.

## Facility chores (`FacilityChoreService`)
A chore is a list of targets on the scene. Each target needs a specific item dropped on it (`drop`) or a tap/swipe (`tap`). Chores can be done in any order and are resumable. Finishing one gives condition +20, coins +2 and the event `choreDone(facility, choreId)`.

| Facility | Chores |
|---|---|
| Lobby | welcome_drinks, tidy_lobby |
| Pool | pool_towels, floaties, loungers, umbrellas, pool_drinks, pool_toys, skim_pool |
| Spa | spa_towels, slippers, massage_room, candles, foot_spa, spa_products, clean_spa |
| Playroom | organize_toys, refill_toybox, clean_play, arrange_books, help_play, ball_pit |
| Garden | water_plants, sweep_paths, arrange_flowers, decorate_garden, fountain |
| Rooftop | birthday_party, decorate_tables, party_food, celebrate |
| Laundry | restock_supplies (toiletry boxes → shelf: soap +6, toilet paper +6) |

Pool rules: a lifeguard is always on the chair, kids wear floaties, and there is no diving or running.

## Laundry (`LaundryService`)
```mermaid
stateDiagram-v2
  idle --> idle : sortItem (dirty → basket)
  idle --> washing : startWash (basket has items)
  washing --> washed : washDone (after 3 s animation)
  washed --> drying : moveToDryer
  drying --> dried : dryDone
  dried --> idle : foldItem ×n → foldedWaiting → shelveItem → inventory +1
```
Dirty linen comes only from housekeeping (used towels, stripped sheets) and mission seeds. Clean linen is consumed by housekeeping and by towel requests.

## Maintenance (`MaintenanceService`)
Issues are spawned by missions and, after the workshop unlocks, rarely (1 in 5 nights) on a vacant ready room or a facility. A room with an issue is `maintenance` and cannot be assigned. Fixing uses the chore engine with child-safe tools:

| Issue | Steps |
|---|---|
| leakyTap | spanner → tap ×3 |
| bulb | drag new bulb → lamp |
| brokenChair | glue → chair leg, tap ×2 |
| dirtyWindow | sponge → 3 spots |
| soapDispenser | soap bottle → dispenser |
| elevator | toolbox → panel, press 3 buttons |
| poolCleaning | net → 4 leaves |
| plants | watering can → 3 plants |
| squeakyDoor | oil can → hinge ×2 |
When fixed, the room goes `maintenance → available`, which needs a quick inspection, or the facility condition is set to 100. Reputation +1.

## Staff automation (`StaffManager.runShift`)
| Role | Department | Routine per shift |
|---|---|---|
| Receptionist | reception | checks in the first waiting guest into the best ready room and hands the key |
| Bellhop | bellhop | delivers all keyed luggage |
| Housekeeper | housekeeping | cleans + inspects one dirty room (uses supplies) |
| Chef | kitchen | cooks one dish that an open request or order needs |
| Waiter | restaurant | serves one waiting table from prepared dishes, or clears a dirty one |
| Pool attendant | pool | finishes the active pool chore |
| Maintenance worker | maintenance | fixes one issue |

Shifts run every 30 s while in the hotel and on every Good night. The player can always do the same work by hand.
