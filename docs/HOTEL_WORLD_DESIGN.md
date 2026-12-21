# Hotel World Design

## Cutaway layout (reference 1920×1080, side view)
```
 ┌─────────────────────────── ROOFTOP (event terrace) ───────────────────────────┐
 │  F3  [301 VIP suite      ] [302 Honeymoon suite ]  ▲                          │
 │  F2  [201 Deluxe][202 Garden-view][203 Kids][204 Family]  ║ elevator           │
 │  F1  [101 Std][102 Twin][103 Family][104 Std]            ║                     │
 │  G   LOBBY + RECEPTION │ RESTAURANT + KITCHEN │ LAUNDRY │ workshop             │
 └──────────────┬───────────────────────────────────────────────────────────────┘
   GARDEN (left)          POOL (right)          SPA + PLAYROOM (annex)
```
The map screen draws this as one illustrated building, with the garden, pool and annex around it. Each area is a tappable region. Locked areas are drawn in pencil only (no watercolour) with a padlock and the star/mission count needed. The area for the active mission has a pulsing glow.

## Areas
| Area | Facility id | Unlock (missions completed) | Scene contents | Activities |
|---|---|---|---|---|
| Lobby & reception | `lobby` | 0 | Desk + bell, key rack, sofas, plants, trolley, welcome-drink station, elevator, info board | Greet, check in, assign room, give key, guide, welcome drinks, checkout |
| Floor 1 rooms | `rooms` | 0 | Corridor, 4 doors, elevator | Luggage, room service, housekeeping |
| Laundry & housekeeping | `laundry` | 16 | Washer, dryer, sorting baskets, folding table, linen shelves, supply shelf, cleaning cart | Sort, wash, dry, fold, shelve, restock toiletries |
| Restaurant & kitchen | `restaurant` | 21 | 4 tables, buffet (4 trays), juice counter, kitchen stove, pass, sink, serving trolley | Cook, serve, clear, wash dishes, refill buffet |
| Pool | `pool` | 40 | Main pool + kids' pool, loungers, umbrellas, towel cabinet, drinks cart, lifeguard chair | Towels, floaties, loungers, umbrellas, drinks, toys, skim leaves |
| Spa | `spa` | 45 | Reception nook, massage room, foot spa, towel station, relaxation area, beauty corner | Towels, slippers, massage table, music, candles, products, clean |
| Playroom | `playroom` | 48 | Toy shelves, blocks, books, ball pit, drawing table, mats | Organise toys, refill box, clean, books, play with kids, ball pit |
| Maintenance workshop | `workshop` | 56 | Toolboard (child-safe tools: spanner, glue, sponge, oil can, bulb box, net) | Fix issues |
| Garden | `garden` | 61 | Flower beds, paths, fountain, benches, trees | Water plants, sweep paths, arrange flowers, decorate, fountain |
| Floor 2 rooms | `floor2` | 61 | 201 Deluxe, 202 Garden-view, 203 Kids' theme, 204 Family | as Floor 1 |
| Rooftop & events | `rooftop` | 65 | Terrace, party tables, garland posts, buffet table | Birthday party, decorate tables, prepare food, celebrate |
| Floor 3 suites | `floor3` | 71 | 301 VIP suite, 302 Honeymoon suite | as Floor 1 |

## Room catalogue (per property; the same layout is used in every property)
| Room | Type | Floor | Capacity |
|---|---|---|---|
| 101 | Standard | 1 | 2 |
| 102 | Twin | 1 | 2 |
| 103 | Family | 1 | 4 |
| 104 | Standard | 1 | 2 |
| 201 | Deluxe | 2 | 2 |
| 202 | Garden-view | 2 | 2 |
| 203 | Kids' themed | 2 | 3 |
| 204 | Family | 2 | 4 |
| 301 | VIP suite | 3 | 4 |
| 302 | Honeymoon suite | 3 | 2 |

## Properties (expansion)
| # | Property | Unlock | Palette accent | Signature scenery |
|---|---|---|---|---|
| 1 | Sunny Garden Inn | start | Garden green `#AAC497` | Rolling hills, flower meadow |
| 2 | Seaside Resort | 20 missions | Sky blue `#BCDCE9` | Ocean, beach, sailboat |
| 3 | Mountain Lodge | 35 | Wood `#B99070` | Pine forest, peaks, fireplace glow |
| 4 | Forest Retreat | 50 | Soft green `#D0DFC2` | Tall trees, picnic blanket, deer silhouettes |
| 5 | Snow Resort | 65 | Snow white / lavender | Snowy peaks, snowman |
| 6 | Castle Hotel | 80 | Lavender `#D4C7E5` | Towers, flags, ballroom windows |
| 7 | Tropical Island Hotel | 95 | Warm yellow `#F4D795` | Palm trees, lagoon, hammock |

Each property has its own `HotelState` (rooms, guests, inventory, decorations, upgrades). Facility unlocks follow global mission progress, and coins and stars are global.

## Navigation
* The bottom bar shows area tabs (Lobby, Rooms, Restaurant, Pool, Spa, Playroom, Laundry, Garden, Rooftop, Workshop). Locked tabs show a padlock.
* Rooms screen: the corridor of the current floor plus an elevator panel (floor buttons). The elevator animates the doors and slides the view.
* Tapping a door opens the room interior with a door-opening transition.
