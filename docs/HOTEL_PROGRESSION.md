# Hotel Progression

## Resources
* Coins (spendable), Stars (thresholds only, never spent), Reputation 0–100 → 1–5 hearts.

## Unlock schedule (missions completed)
| Count | Unlock |
|---|---|
| 0 | Lobby, Floor 1 (101–104) |
| 16 | Laundry |
| 20 | Seaside Resort |
| 21 | Restaurant & kitchen |
| 35 | Mountain Lodge |
| 40 | Pool |
| 45 | Spa |
| 48 | Playroom |
| 50 | Forest Retreat |
| 52 | Staff: Housekeeper |
| 56 | Maintenance workshop |
| 58 | Staff: Bellhop |
| 61 | Garden, Floor 2 (201–204) |
| 64 | Staff: Receptionist |
| 65 | Rooftop, Snow Resort |
| 70 | Staff: Chef, Waiter |
| 71 | Floor 3 (301 VIP, 302 Honeymoon) |
| 75 | Staff: Pool attendant |
| 80 | Staff: Maintenance worker, Castle Hotel |
| 95 | Tropical Island Hotel |

## Upgrades (`HotelUpgradeManager`)
Each target has levels 1–3. Level n costs `base × n` coins and needs `stars ≥ starGate × n`.

| Target | Base cost | Star gate | Visible change per level |
|---|---|---|---|
| reception | 60 | 20 | L1 flower vase + lamp; L2 wooden carved desk; L3 chandelier + rug |
| guestRooms | 80 | 25 | L1 curtains + rug; L2 large window; L3 wall art + plants |
| beds | 70 | 25 | L1 quilt; L2 canopy headboard; L3 four-poster |
| furniture | 70 | 30 | L1 armchair; L2 sofa; L3 bookshelf + warm lamps |
| restaurant | 80 | 30 | L1 tablecloths; L2 hanging lamps; L3 flower centrepieces |
| kitchen | 60 | 30 | L1 copper pans; L2 herb pots; L3 big stove |
| pool | 90 | 40 | L1 striped umbrellas; L2 slide (gentle, kids' pool); L3 palm planters |
| spa | 90 | 45 | L1 lanterns; L2 bamboo screen; L3 water feature |
| playroom | 70 | 45 | L1 rainbow rug; L2 slide; L3 treehouse corner |
| laundry | 50 | 20 | L1 bigger basket; L2 second shelf; L3 shiny machines |
| garden | 80 | 50 | L1 bench; L2 rose arch; L3 gazebo |
| exterior | 100 | 50 | L1 window boxes; L2 striped awning; L3 flag + lights |

Upgrades are per property. Buying one plays the hammer-and-sparkles animation, and the scene redraws with the new level at once.

## Decorations
The catalogue has about 40 items (beds, sofas, chairs, tables, lamps, curtains, rugs, pictures, mirrors, plants, shelves, toys), grouped Basic/Family/Premium/VIP/Theme. Each item has 3–4 colour variants and a star threshold. Placing decorations is free, because the threshold is the only gate, which keeps the economy gentle.

## Hotel rating
`1 + reputation ~/ 25`, shown as hearts in the top bar. Reputation: +1 or +2 per checkout, +1 per fix, +1 per finished chore, and +3 per mission.
