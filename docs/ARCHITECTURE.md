# My Happy Hotel – Architecture

## 1. Principles
1. **The game engine is plain Dart.** Everything under `lib/core/engine` and `lib/features/*/domain` imports no Flutter widget code. It can be unit-tested and driven by a bot.
2. **One immutable aggregate per hotel.** `HotelState` holds every room, guest, reservation, piece of luggage, task, staff member, facility, inventory count and decoration for one property. `GameState` holds the properties plus global progress and settings.
3. **Services are stateless.** Each service is a class of pure methods: `ActionResult act(HotelState s, …)`. An `ActionResult` carries the new state, the `GameEvent`s produced, and a child-friendly `Hint` when an action is refused (wrong room, missing towels…). Refusals never mutate state.
4. **One controller.** `HotelGameController` (a Riverpod `Notifier<GameState>`) is the only object that commits results. It routes events to `HotelMissionManager`, `RewardManager` and `AudioManager`, then asks `SaveGameManager` to persist the result (debounced).
5. **Widgets only render and forward gestures.** Validation such as "is this room assignable?" lives in `RoomAvailabilityValidator`, never in a widget.
6. **Properties are data.** A new hotel location is a `PropertyDef` (theme palette, scenery painter id, room list) and reuses every service unchanged.

## 2. Layers

```mermaid
flowchart TD
  UI[Presentation: screens, painters, drag targets] -->|intents| C[HotelGameController (Riverpod Notifier)]
  C -->|pure calls| S[Domain services]
  S -->|ActionResult: state + events + hint| C
  C --> M[HotelMissionManager]
  C --> R[RewardManager]
  C --> A[AudioManager]
  C --> P[SaveGameManager]
  P --> H[(Hive box 'happy_hotel')]
  C -->|GameState| UI
```

| Layer | Folder | Depends on |
|---|---|---|
| App shell | `lib/app` (router, theme) | everything |
| Core | `lib/core` (engine aggregate, events, ids, art kit, audio, storage) | – |
| Features | `lib/features/<feature>/{data,domain,presentation}` | core, other features' **domain** only |
| Shared UI | `lib/shared/widgets` | core |

## 3. Domain services and responsibilities

| Service | Responsibility |
|---|---|
| `HotelGameController` | Single commit point; exposes intents to the UI; staff shift timer; night cycle |
| `HotelWorldManager` | Builds a fresh `HotelState` for a property; unlocks floors/rooms/facilities from progress |
| `GuestManager` | Spawning guests, status transitions, night advance, request generation, satisfaction |
| `ReservationManager` | Creates reservations, check-in/out status flags |
| `ReceptionService` | Welcome → booking card → assign → key hand-over → guide; checkout desk interactions |
| `RoomAssignmentService` | Picks/validates a room for a reservation (uses `RoomAvailabilityValidator`) |
| `RoomStateManager` | The only code that changes `RoomState`; enforces the legal transition table |
| `LuggageService` | Trolley loading, delivery validation, ownership |
| `HousekeepingService` | Cleaning checklist actions, supply consumption, dirty linen output |
| `RoomInspectionService` | Inspection → Ready; refuses when supplies are missing |
| `RoomServiceManager` | Request tasks, trolley loading from storage/kitchen, delivery validation |
| `RestaurantService` | Tables, diners, recipes, serving, clearing, dish washing, buffet |
| `FacilityChoreService` | Generic drag/tap chore engine used by Pool, Spa, Playroom, Garden, Rooftop, Lobby |
| `PoolService` / `SpaService` / `PlayroomService` / `GardenService` / `EventService` | Facility-specific chore catalogues + visitor logic on top of the chore engine |
| `LaundryService` | Sort → wash → dry → fold → shelve; produces clean linen |
| `MaintenanceService` | Issues on rooms/facilities, tool mini-game steps, operational status |
| `StaffManager` | Hiring, assignment, automatic routine work per shift |
| `HotelTaskManager` | Task creation, status machine, duplicate-completion guard |
| `HotelMissionManager` | Mission catalogue, start/seed, objective counters, completion |
| `HotelProgressManager` | Coins, stars, reputation, unlock thresholds |
| `HotelUpgradeManager` | Upgrade catalogue, purchases, visual levels |
| `HotelExpansionManager` | Property unlocks and switching |
| `RoomDecorationService` | Furniture placement layouts per room/area |
| `RewardManager` | Converts events to coins/stars/reputation; mission reward exactly once |
| `SaveGameManager` | Serialize/deserialize `GameState`, schema versioning, debounced writes |
| `AudioManager` | SFX pool, music loop, narration, toggles |

## 4. State model

```mermaid
classDiagram
  GameState "1" --> "1" HotelProgress
  GameState "1" --> "1" GameSettings
  GameState "1" --> "*" HotelState : properties
  HotelState "1" --> "*" HotelRoom
  HotelState "1" --> "*" Guest
  HotelState "1" --> "*" Reservation
  HotelState "1" --> "*" Luggage
  HotelState "1" --> "*" HotelServiceTask
  HotelState "1" --> "*" StaffMember
  HotelState "1" --> "*" FacilityState
  HotelState "1" --> "1" Inventory
  HotelState "1" --> "1" RestaurantState
  HotelState "1" --> "1" LaundryState
  HotelState "1" --> "*" MaintenanceIssue
  Guest --> Reservation : reservationId
  Guest --> HotelRoom : assignedRoomId
  Luggage --> Guest : guestId
  Luggage --> HotelRoom : destinationRoomId
  HotelServiceTask --> Guest
  HotelServiceTask --> HotelRoom
```

Ownership is by id. `Guest.assignedRoomId`, `HotelRoom.assignedGuestId`, `Luggage.guestId/destinationRoomId` and the key (`HotelRoom.keyHolderGuestId`) are written together inside one `ActionResult`, so they can never disagree. `HotelStateInvariants.check()` (used in tests and in debug builds) verifies:
* every occupied room has exactly one guest pointing back at it;
* no guest points at a room that isn't occupied by them;
* luggage destinations equal their owner's room;
* no two active tasks complete the same request.

## 5. Navigation

`go_router` routes (all landscape):

| Route | Screen |
|---|---|
| `/` | Home (illustrated exterior) |
| `/map` | Hotel cutaway map |
| `/hotel/lobby` | Lobby & reception |
| `/hotel/floors` | Floors, corridors and elevator |
| `/hotel/room/:roomId` | Room interior (cleaning, guest, maintenance, decorating) |
| `/hotel/luggage` | Luggage trolley run |
| `/hotel/room-service` | Storage, kitchen pass and service trolley |
| `/hotel/restaurant` | Restaurant & kitchen |
| `/hotel/facility/:facilityId` | Pool, spa, playroom, garden, rooftop |
| `/hotel/laundry` | Laundry |
| `/hotel/maintenance` | Maintenance workshop |
| `/hotel/staff`, `/hotel/upgrades`, `/hotel/properties`, `/missions` | Management |
| `/roleplay`, `/makeover`, `/story`, `/challenge` | Game modes |
| `/settings` | Settings (parental gate) |

Every `/hotel/*` screen sits inside `GameShell`: top bar (hotel name, mission, coins, stars, reputation, settings, home), left rail (arrival/checkout queue, requests, active tasks), centre scene, right panel (mission, selected guest, context actions) and bottom bar (area navigation, inventory, good-night button).

## 6. Rendering & assets
* Environments, characters, furniture and items are drawn by `CustomPainter`s that share one **Sketch Kit** (`lib/core/art`): wobbly seeded outlines in muted pencil colours, layered translucent watercolour washes, soft shadows and a paper-grain overlay image (`assets/textures/paper.png`).
* Characters are **procedural sprite rigs**: one painter per species with a `Pose` and an animation phase `t ∈ [0,1)`. Every pose is reproducible, so a "sprite sheet" is the rig sampled at N phases. `tool/render_asset_sheets_test.dart` exports PNG reference sheets into `assets/generated/` for the asset bible.
* Only the scene for the current route is built; painters are `const`-constructed and `RepaintBoundary`-wrapped; animated layers repaint via `Listenable`s, not `setState` on the whole screen.

## 7. Persistence
`SaveGameManager` writes the JSON of `GameState` to Hive (`happy_hotel` box, key `save_v1`) 400 ms after the last change and immediately on `AppLifecycleState.paused`. See `SAVE_GAME_SPECIFICATION.md`.

## 8. Audio
`AudioManager` owns a small pool of `AudioPlayer`s for SFX and one looping music player. All sounds are original WAV files synthesized by `tool/generate_audio.py`. Narration uses `flutter_tts` when "Voice" is on. See `GAME_DESIGN_DOCUMENT.md §Audio`.

## 9. Adding a new hotel location
1. Add a `PropertyDef` in `features/progression/data/properties.dart` (id, name, palette, scenery, unlock threshold).
2. Add scenery painters for its exterior/outdoor theme (interiors are shared and tinted by the palette).
3. Nothing in services changes: `HotelWorldManager.createProperty(def, progress)` builds its rooms and facilities.
