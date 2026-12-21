# Testing Strategy

## Layers
| Layer | Tooling | Location |
|---|---|---|
| Domain unit tests | `flutter_test` (pure Dart) | `test/domain/*` |
| Mission catalogue validation | static rules | `test/missions/mission_catalog_test.dart` |
| Campaign bot | plays missions 1–100 through `GameEngine` | `test/missions/campaign_bot_test.dart` |
| Persistence | round-trip JSON + invariants | `test/persistence/*` |
| Widget tests | landscape surface 1920×1080 and 2340×1080 (phone), 2048×1536 (iPad) | `test/widgets/*` |
| Asset sheets | renders painters to PNG | `tool/render_asset_sheets_test.dart` (run manually) |

## Coverage map (from the brief)
* **Guests**: arrival, check-in, room assignment, occupancy, service request, checkout → `guest_lifecycle_test.dart`.
* **Rooms**: available, occupied, checkout pending, dirty, cleaning, ready, maintenance, refusing unavailable rooms, illegal transitions → `room_state_test.dart`.
* **Housekeeping**: rubbish, bed, towels, toiletries, completion, readiness, missing supplies → `housekeeping_test.dart`.
* **Luggage**: ownership, destination, delivery, duplicate delivery → `luggage_test.dart`.
* **Services**: room service, restaurant, pool towels, spa items, laundry, maintenance → `services_test.dart`.
* **Progression**: load all missions, unlock rules, objectives, single reward, restore → `progression_test.dart` + catalogue + bot.
* **Widgets**: home, map, lobby, floors, room, luggage, housekeeping, restaurant, pool, missions → `screens_test.dart`.

## Commands
```
flutter analyze
flutter test
flutter build apk --release
flutter build ios --release --no-codesign
```
