# Room Management Specification

## Room states
| State | Meaning | Assignable |
|---|---|---|
| locked | Floor not unlocked yet | no |
| available | Vacant and clean, waiting for inspection (after a repair or first opening of a floor) | no |
| occupied | A guest is assigned (from assignment until checkout) | no |
| checkoutPending | Key returned, guest collecting belongings | no |
| needsCleaning | Guest gone, mess generated, housekeeping task open | no |
| cleaning | At least one cleaning action done | no |
| inspection | All checklist steps done, waiting for the inspection star | no |
| ready | Inspected, stocked, vacant | **yes** |
| maintenance | An open maintenance issue | no |

## Transition table (enforced by `RoomStateManager.transition`)
```mermaid
stateDiagram-v2
  [*] --> locked
  locked --> available : floor unlocked
  available --> ready : inspect (supplies stocked)
  ready --> occupied : assignRoom
  occupied --> checkoutPending : key returned
  checkoutPending --> needsCleaning : guest departs
  needsCleaning --> cleaning : first cleaning action
  cleaning --> inspection : checklist complete
  inspection --> ready : inspect
  ready --> maintenance : issue reported
  available --> maintenance : issue reported
  maintenance --> available : issue fixed
  occupied --> needsCleaning : gentle reset (guest leaves early)
```
Any other transition throws `IllegalRoomTransition`, which is a programming error and covered by tests.

## RoomAvailabilityValidator
`canAssign(room, reservation)` returns `null` (ok) or a `Hint`:
1. `room.roomState != ready` → `roomNotReady` (covers cleaning, maintenance, inspection, locked, available).
2. `room.assignedGuestId != null` → `occupied`.
3. `reservation.roomTypeRequired && room.roomType != reservation.roomType` → `wrongRoomType`.
4. `room.capacity < reservation.guestCount` → `roomTooSmall`.

`compatibleRooms(state, reservation)` lists rooms for the booking card highlights. The best match (requested type first, then smallest capacity that fits) is suggested with a glow.

## Keys
Each room has a single key, represented by `keyHolderGuestId`. The key is "on the rack" when this is null. Giving a key requires the guest to be assigned to that room. Returning it clears the field and moves the room to `checkoutPending`.

## Floors
`floorNumber` 1 → always unlocked. 2 → unlocked at 61 completed missions. 3 → unlocked at 71. Rooms on a newly unlocked floor start `ready`, because they come freshly prepared by the builders.

## Upgrades & decoration
`guestRooms`, `beds` and `furniture` upgrade levels (0–3) change the room painter: bed style, sofa, large window, plants and warm lamps. Decorations are per room (`decor[roomId]`) and are drawn on top.
