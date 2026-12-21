# Mission Design

The source of truth is `lib/features/missions/data/mission_catalog.dart`, which holds 100 campaign missions, 10 story chapters and 8 challenges. `test/missions/mission_catalog_test.dart` checks the rules below, and `test/missions/campaign_bot_test.dart` plays all 100 campaign missions in order through the real engine.

## Schema
`HotelMission { missionId, number, title, band, location, guestCount, objectives[], sequential, seeds, requiredFacilities, requiredStaff, requiredSupplies, reward{coins, stars, reputation}, unlockAfter, tutorial, story[] }`

* **Objectives** count events produced *after* the mission starts. Types: `greet, viewRooms, assignRoom, giveKey, checkIn(filter guestType|roomType), guide, luggage, chore(filter facility[:chore]), checkout, happyCheckout, bed, towels, bathroom, toiletries, collectLinen, cleanRoom(filter roomType), decorate, laundryFold, roomService(filter item), cook(filter dish), serve, clearTable, washDishes, refillBuffet, fix(filter issue), hire, assign, upgrade(filter target), night`.
* **Seeds** create the guests, mess, diners and issues the mission needs, so every mission can be finished from any earlier save. If there are not enough suitable vacant rooms, a *gentle reset* runs: guests left over from earlier missions say goodbye happily and the helper team tidies their rooms.
* **requiredSupplies** is topped up at mission start (never reduced).

## Rules (validated by tests)
1. Missions are numbered 1–100 and unlock strictly in order (`unlockAfter` = previous).
2. Every `requiredFacilities` entry, and every facility implied by objectives (cook → restaurant, laundryFold → laundry, chore:pool → pool, fix → workshop…), is unlocked at `number − 1` completed missions.
3. Room-type filters only name types on floors unlocked by then.
4. `hire/assign` missions only need staff unlocked by then, and the cumulative coins earned by then are enough to pay for them.
5. `upgrade` missions: cumulative coins ≥ upgrade cost and stars ≥ star gate.
6. Seeded arrivals + stayers + departing + dirty rooms ≤ unlocked rooms.
7. Difficulty grows by the number of objectives and areas, never by timers.

## Bands
| Levels | Band | Focus |
|---|---|---|
| 1–10 | Little Receptionist | greet, room board, assign, key, luggage, family, group, welcome drinks, guide, checkout |
| 11–20 | Happy Housekeeping | bed, clean, towels, bathroom, toiletries, linen, folding, two rooms, decorating, family room |
| 21–35 | Room Service | water, juice, breakfast tray, sandwich, fruit basket, pillow, blanket, multi requests, restock, family stay, milk & cookies, baby cot, toys, towels ×2, 4 requests |
| 36–50 | Restaurant & Pool | pancakes, table service, clear, buffet, dishes, pool towels, floaties, loungers, pool toys, pool drinks, spa towels, slippers, spa room, playroom, recreation day |
| 51–65 | Hotel Operations | checkouts, double clean, hire, assign, luggage rush, laundry day, tap, bulb, upgrade reception/restaurant/rooms, garden, door, window, many requests |
| 66–80 | Resort Management | rooftop, family suites, spa opening, bigger pool, birthday, many families, VIP, honeymoon, garden party, busy checkout, renovate floors, kids' room, playroom party, elevator, resort ready |
| 81–100 | Hotel Manager | multiple floors, arrival wave, every room type, hotel-wide clean, departments, team captain, kitchen+corridors, spa deluxe, garden upgrade, holiday feast, exterior, pool party, laundry mountain, fix-it day, grand checkout, family reunion, royal treatment, festival, five-star service, excellence |

## Holiday Story chapters (sequential objectives, narration)
1. The Panda Family Arrives (welcome, family room, 3 suitcases, juice, pool towels, dinner, bedtime, checkout) – needs pool (40).
2. Bella's Birthday Surprise – rooftop (65).
3. Kiki's Snowy Holiday – spa (45).
4. Leo's Lost Teddy – playroom (48).
5. The Mouse Twins' Pool Day – pool (40).
6. Grandma Tutu's Garden – garden (61).
7. Ruby's Rainy Day – playroom + restaurant (48).
8. Ollie Learns to Fold – laundry (16).
9. Coco's Fancy Dinner – restaurant (21).
10. Poppy's Big Goodbye – lobby (10).

## Challenges (optional, forgiving)
Clean three rooms · Two check-ins · Four room-service deliveries · Laundry sprint (fold 6) · Pool prep (2 chores) · Breakfast rush (serve 3) · Fix-it (2 issues) · Happy checkout ×2. The optional relaxed timer is 5 minutes. When it runs out the child sees "Great try!" and can keep going.
