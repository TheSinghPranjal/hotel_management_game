# Asset Bible – My Happy Hotel

## 1. Production approach
All artwork is **original and procedural**. Everything is drawn at runtime by `CustomPainter`s built on one shared **Sketch Kit** (`lib/core/art/sketch.dart`). There are four reasons:
* one cohesive hand-drawn watercolour look across ~200 visual elements;
* infinite resolution on every phone and tablet, with no stretched bitmaps;
* every pose and every room state (messy → clean, upgrade levels, colour variants) can be animated and recoloured;
* tiny install size.

Bitmap assets that *are* shipped:
| File | Generator | Purpose |
|---|---|---|
| `assets/textures/paper.png` (512², tileable) | `tool/generate_paper.py` | Paper grain overlay on every scene |
| `assets/audio/*.wav` | `tool/generate_audio.py` | All sounds + music loop (original synthesis) |
| `assets/generated/*.png` | `tool/render_asset_sheets_test.dart` | Reference sheets: character pose sheets, items, furniture, scenes (art review + store screenshots) |
| App icons (Android mipmaps, iOS AppIcon) | rendered from `AppIconPainter` | Launcher icon |

## 2. Style rules (the "Sketch Kit")
| Rule | Implementation |
|---|---|
| Watercolour fills | `Sketch.wash()` draws 3 offset translucent layers (α 0.55/0.25/0.15) with a 1.5–3 px blur mask and a darker "pooled" edge |
| Coloured-pencil outlines | `Sketch.outline()` draws the path twice with seeded ±1.2 px jitter, stroke 1.6–2.4 px, colour = fill darkened 35 % and desaturated (never black) |
| Imperfect edges | `Sketch.wobblyRect/wobblyOval/wobblyPath` sample the shape and displace points with seeded noise (stable between frames) |
| Soft shadows | `Sketch.shadow()` = warm brown `#7A5A40` at α 0.12, blur 6–10 px, offset down-right |
| Paper texture | `PaperOverlay` widget tiles `paper.png` with `BlendMode.multiply` at 35 % |
| Light | Indoor: warm radial glows `#F4D795` α 0.25; outdoor: sky gradient + soft sun |

## 3. Palette (`lib/core/art/palette.dart`)
| Token | Hex | Use |
|---|---|---|
| paper | `#FFF3E2` | backgrounds |
| wall | `#EADBC8` | interior walls |
| wood | `#B99070` | furniture, floors |
| accent | `#E69B85` | hotel accent, buttons |
| garden | `#AAC497` | plants, grass |
| softGreen | `#D0DFC2` | panels, success |
| sky | `#BCDCE9` | sky, water, info |
| lavender | `#D4C7E5` | spa, night, VIP |
| yellow | `#F4D795` | lights, stars, coins |
| ink | `#6B5444` | text & pencil lines (brown, not black) |

## 4. Characters (`CharacterPainter`)
**Rig parts** (drawn back to front): tail → back arm → legs → body/outfit → front arm → head (shape per species) → ears → face markings → eyes/nose/mouth → accessory.
**Proportions**: head = 46 % of height, body = 34 %, legs = 20 %. Children are drawn at 0.78 scale. Eyes are large ovals with two highlights.

| Id | Name | Species | Fur / secondary | Outfit | Accessory |
|---|---|---|---|---|---|
| milo_panda | Milo the Panda | panda | cream / charcoal patches | garden green | scarf |
| bella_bunny | Bella the Bunny | bunny | oat / pink | lavender | bow |
| coco_cat | Coco the Cat | cat | caramel / cream | sky | round glasses |
| ollie_puppy | Ollie the Puppy | puppy | biscuit / brown ears | coral | bandana |
| ruby_fox | Ruby the Fox | fox | orange / white | green | flower |
| leo_lion | Leo the Lion Cub | lion | golden / mane | sky | backpack |
| kiki_penguin | Kiki the Penguin | penguin | slate / white | coral | scarf |
| tutu_turtle | Tutu the Turtle | turtle | leaf / shell brown | lavender | sun hat |
| nino_mouse | Nino the Mouse | mouse | grey / pink | yellow | cap |
| poppy_bear | Poppy the Bear | bear | brown / tan | coral | headband |
| Families | Mei & Bao Panda, Lulu & Bun Bunny, Kit, Daisy Puppy, Rusty Fox, Lily Lion, Pip Penguin, Mama & Nina Mouse, Benji Bear | | | | |
| Staff | Rosa Raccoon (reception), Benny Beaver (bellhop), Daisy Sheep (housekeeper), Chef Barnaby Bear, Pip Squirrel (waiter), Fin Otter (pool), Gus Goat (maintenance) | | | | role accessories: bellhop cap, apron, chef hat, whistle, tool belt |

**Poses** (`Pose` enum): idle, walk, waiting, greeting, happy, confused, sleeping, eating, swimming, celebrating, carrying, checkingOut, sitting.
**Sheet naming**: `assets/generated/characters/<id>_<pose>_<frame>.png`, 8 frames per cycle (phase = frame/8). Atlas: `assets/generated/characters/<id>_sheet.png` (13 poses × 8 frames, 160×200 cells).

## 5. Items (`ItemPainter`)
One painter per `ItemType` (≈80 items), drawn in a 100×100 design box with a centred transparent background. Groups: linen and toiletries, pantry, dishes, chore items, child-safe tools, cooking equipment, luggage, keys and misc. Naming: `assets/generated/items/<item>.png`.

## 6. Furniture & decor (`FurniturePainter`)
Bed (4 styles by upgrade level + canopy + kids' star bed), wardrobe, nightstand, desk, sofa, armchair, chair, table, lamp (table/floor), curtains, rug (round/long), picture (hill/sea/castle), mirror (oval/gold), plant (small/big/palm), shelf, teddy, toy train, vase, clock, bunting, lantern, fishbowl, rocking horse. Each has 4 colour variants. Naming: `assets/generated/furniture/<kind>_<variant>.png`.

## 7. Scenes (`lib/core/art/scenes/`)
| Scene | Painter | Layers |
|---|---|---|
| Exterior / home | `ExteriorPainter(property, upgrades)` | sky → scenery (meadow/sea/mountain/forest/snow/castle/tropical) → building → awning/flags → path → plants |
| Hotel map | `HotelMapPainter` | cutaway building, floors, area plates, garden, pool, annex |
| Lobby | `LobbyPainter(level)` | wall + wainscot → windows → desk + key rack + bell → sofas → elevator → plants → rug |
| Corridor / floors | `CorridorPainter(floor)` | wall, doors (state colour tags), lamps, carpet, elevator |
| Guest room | `RoomInteriorPainter(room, levels)` | wall/window/curtains → bed (made/messy) → nightstand/lamp → bathroom alcove (sink/mirror/towel rail/paper) → mess layers |
| Restaurant | `RestaurantPainter` | kitchen pass, stove, buffet, tables, windows |
| Pool | `PoolPainter` + `WaterPainter` | sky, deck tiles, main + kids pool water, lifeguard chair, loungers |
| Spa | `SpaPainter` | lavender walls, massage table, shelves, foot spa, plants |
| Playroom | `PlayroomPainter` | rainbow rug, shelves, ball pit, drawing table |
| Laundry | `LaundryPainter` | washer, dryer, baskets, folding table, shelves |
| Workshop | `WorkshopPainter` | pegboard, workbench, issue close-ups |
| Garden | `GardenPainter` | trees, flower beds, path, fountain, benches |
| Rooftop | `RooftopPainter` | evening sky, terrace rail, party tables, string lights |

## 8. UI illustrations
Buttons are watercolour "pebbles" (`SketchButton`), panels are torn-paper cards (`PaperCard`), counters (coins/stars/hearts) are hand-drawn icons, and speech bubbles use a wobbly outline and a tail.

## 9. Transparency
All painters draw only their subject, so every exported PNG has a transparent background (scenes excepted).

## 10. Naming conventions
`snake_case`, `<category>/<subject>[_<variant|pose>][_<frame>].png`. Frame numbers are zero-padded to 2 digits.
