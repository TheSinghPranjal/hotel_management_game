# Save Game Specification

## Storage
* Hive box `happy_hotel`, key `save_v1`, value = JSON string of `GameState`.
* `SaveStore` interface: `HiveSaveStore` (app) and `MemorySaveStore` (tests).

## What is saved
Everything in `GameState`, so the hotel reopens exactly as it was left:
hotel layout and room states, cleanliness and cleaning checklists, guests (status, room, key, satisfaction, stay progress), reservations, luggage (state and trolley contents), service trolley, every task with its progress, staff hires and assignments, facilities (condition, half-finished chores), restaurant (tables, orders, prepared dishes, cooking step, buffet), laundry stage and counts, maintenance issues, decorations per area, upgrades per property, coins, stars, reputation, completed and rewarded missions, the active mission and its counters, unlocked properties, the active property, tutorials seen, challenge bests, and settings.

## Write policy
* Debounced 400 ms after each committed change.
* Immediate flush on `AppLifecycleState.paused`/`detached`.
* Writes are serialized (one in flight). The JSON is fully built before `box.put`, so a write is atomic as far as Hive is concerned.

## Versioning
`schemaVersion: 1`. `SaveGameManager.migrate(json)` upgrades older versions step by step. Unknown or corrupt data is kept as `save_corrupt_<timestamp>`, and a fresh game starts (the child never sees a crash).

## Integrity
* `rewardedMissions` makes mission rewards idempotent across restarts.
* Task completion is guarded by status, so replaying an action after a restore cannot double-pay.
* Ownership invariants (`HotelStateInvariants`) are checked after load in debug builds and in tests (`save_roundtrip_test.dart`).

## Offline
No network use at all. Nothing depends on the real clock: "nights" pass only when the child taps Good night, and staff shifts are counted from in-game play time.
