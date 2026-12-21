# Housekeeping System

## Receiving rooms
`CheckoutService.sayGoodbye` → `RoomStateManager` moves the room `checkoutPending → needsCleaning` → `HousekeepingService.receiveRoom` creates a `CleaningChecklist` (seeded so the mess is varied):

| Item | Amount |
|---|---|
| rubbish | 2–4 pieces (banana peel, paper ball, juice box, wrapper) |
| used towels | 2 |
| bed | blanket messy + 2 pillows on the floor |
| dust spots | 2–3 on table, lamp, window sill |
| bathroom spots | 2 (sink, mirror) |
| restock | towels (2 clean towels), soap (1), toilet paper (1) |

and a `housekeeping` task (`department: housekeeping`, `requiredItems: {towel:2, soap:1, toiletPaper:1}`).

## Actions (any order)
| Gesture | Action | Effect |
|---|---|---|
| Drag rubbish → bin | `collectRubbish` | rubbishLeft −1 |
| Drag used towel → laundry bag | `collectUsedTowel` | usedTowelsLeft −1, laundry.dirtyTowels +1 |
| Swipe blanket upward | `pullBlanket` | consumes 1 clean sheet, laundry.dirtySheets +1, blanketPulled |
| Drag pillow → bed head | `placePillow` | pillowsPlaced +1 |
| Swipe cloth over sparkle spot | `dust` | dustLeft −1 |
| Swipe sponge over bathroom spot | `scrubBathroom` | bathroomLeft −1 |
| Drag towels → rail | `hangTowels` | consumes 2 towels |
| Drag soap → sink | `refillSoap` | consumes 1 soap |
| Drag toilet paper → holder | `placeToiletPaper` | consumes 1 toilet paper |
| Drag gift basket → table (optional) | `placeWelcomeGift` | gift +5 satisfaction for next guest |

The first action moves the room `needsCleaning → cleaning`. When every mandatory step is done, the room moves `cleaning → inspection` and the task becomes `ready`. The child then taps the big inspection star (`RoomInspectionService.inspect`), which plays sparkles and moves the room `inspection → ready`. The task is then `completed`.

## Supplies rule
If inventory lacks a towel, sheet, soap or toilet paper, that action returns `Hint.needTowels` / `needSheets` / `needSoap` / `needToiletPaper`. The room cannot reach `inspection`, because the checklist stays incomplete. The hint bubble offers a shortcut to the Laundry. Before the laundry unlocks (mission 16) the starting stock is large (towels 12, sheets 6, soap 8, toilet paper 8) and missions top up `requiredSupplies`, so early missions never get stuck.

## Visual transformation
The room painter takes the checklist. Each finished step removes its mess layer: rubbish sprites, the crumpled blanket becomes smooth, pillows go to the bed head, dust sparkles fade, towels appear on the rail. A gold star burst plays after every correct action.

## Staff automation
A hired, assigned housekeeper cleans one `needsCleaning` room per shift (every 30 s of play and on each Good-night). Supplies are consumed the same way. If supplies are missing they skip the room and leave a "need supplies" note on the task.

```mermaid
stateDiagram-v2
  needsCleaning --> cleaning : any action
  cleaning --> cleaning : action
  cleaning --> inspection : all mandatory steps
  inspection --> ready : inspect()
```
