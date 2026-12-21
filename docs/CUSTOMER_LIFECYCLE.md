# Customer (Guest) Lifecycle

## Guest states
```mermaid
stateDiagram-v2
  [*] --> arriving : GuestManager.spawnArrival
  arriving --> waitingAtDesk : walks into lobby (immediate in engine)
  waitingAtDesk --> checkingIn : ReceptionService.greet
  checkingIn --> checkingIn : assignRoom (room reserved for guest)
  checkingIn --> keyReceived : giveKey
  keyReceived --> goingToRoom : guide (elevator)
  keyReceived --> inRoom : all luggage delivered
  goingToRoom --> inRoom : all luggage delivered
  inRoom --> inRoom : request served / meal / facility visit
  inRoom --> waitingCheckout : night advance, nightsStayed ≥ nightsTotal
  waitingCheckout --> checkingOut : ReceptionService.takeKeyBack
  checkingOut --> departed : CheckoutService.sayGoodbye
  departed --> [*]
  [*] --> visiting : visitor diner / pool visitor
  visiting --> departed : served
```

## Lifecycle steps and owners
| # | Step | Service | State changes (atomic) |
|---|---|---|---|
| 1 | Guest arrives | `GuestManager.spawnArrival` | Guest(waitingAtDesk), Reservation(pending), Luggage×n(withGuest), Task(checkIn, available) |
| 2 | Approaches reception | UI walk animation | – |
| 3 | Booking shown | `ReceptionService.greet` | guest.greeted, status checkingIn, satisfaction +5 |
| 4 | Check in / assign | `ReceptionService.assignRoom` | validator; room.assignedGuestId = g; guest.assignedRoomId = r; room → occupied; luggage destinations = r |
| 5 | Key | `ReceptionService.giveKey` | room.keyHolderGuestId = g; guest.hasKey; status keyReceived; reservation checkedIn; task checkIn completed; Task(luggage, available) |
| 6 | Luggage | `LuggageService.load/deliver` | luggage onTrolley → delivered; when all delivered: guest inRoom, task luggage completed, first request created from `reservation.requestedServices` |
| 7 | Enters room | – | – |
| 8 | Requests during stay | `GuestManager.advanceNight`, `RoomServiceManager.createRequest` | Task(roomService) with requiredItems |
| 9 | Checks out | `ReceptionService.takeKeyBack` → `CheckoutService.sayGoodbye` | key back; room → checkoutPending; luggage returned; guest departed; room → needsCleaning; Task(housekeeping) |
| 10 | Room to housekeeping | `HousekeepingService.receiveRoom` | CleaningChecklist generated |
| 11 | Ready for next guest | `RoomInspectionService.inspect` | room → ready |

## Invariants
* A guest can hold at most one room, and a room at most one guest.
* `assignRoom` is refused (`Hint.occupied`, `Hint.roomNotReady`, `Hint.roomTooSmall`, `Hint.wrongRoomType`) unless `RoomAvailabilityValidator.canAssign(room, reservation)` passes.
* Luggage keeps its `guestId` forever, and its destination is the owner's room.
* Checkout without a returned key is refused (`Hint.noKey`).
* Checking in a guest who already has a room is refused (`Hint.alreadyCheckedIn`), which prevents duplicate check-ins.

## Satisfaction (never punitive)
Start 70. Greeted +5, key +5, all luggage +5, each request served +8, facility visit +4, upgraded/decorated room +5. Capped at 100. Pending requests at checkout only change the feedback text ("Needs better room service – next time!") and give a smaller tip.

## Checkout feedback
| Condition | Feedback |
|---|---|
| satisfaction ≥ 85 | Very happy (+1 ★) |
| visited a facility | Enjoyed hotel activities |
| pending request left | Needs better room service |
| otherwise | Happy |

Coins = 10 + 5×nights + satisfaction÷10. Reputation +2 (very happy) or +1.
