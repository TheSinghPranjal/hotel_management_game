# My Happy Hotel – Little Hotel Manager · Game Design Document

## Pitch
The child (ages 3–8) runs a small, cosy family hotel drawn like a watercolour picture book. Animal families arrive with suitcases. The child welcomes them, gives them a room key, wheels their luggage upstairs, brings them juice and pillows, tidies their rooms after they leave, and slowly grows the inn into a resort with a pool, spa, playroom, garden and rooftop. Later the child opens six more hotels in new places.

## Pillars
1. **Care, not pressure.** No failure states and no forced timers. A wrong action gets a gentle wiggle and a hint, never a penalty.
2. **Everything is real.** Every guest, key, suitcase, towel and plate is tracked by the engine, so what the child does has visible consequences.
3. **Hands, not reading.** Tap, drag and swipe, with big targets and glowing hints. Text is short and optional narration reads it aloud.
4. **A world that grows.** Upgrades and decorations change the pictures you see.

## Core loop
```mermaid
flowchart LR
  A[Guest arrives] --> B[Greet & check in]
  B --> C[Give key]
  C --> D[Deliver luggage]
  D --> E[Guest stays: requests, meals, pool, spa, play]
  E --> F[Good night → next day]
  F --> E
  F --> G[Checkout: key back, belongings, feedback]
  G --> H[Housekeeping cleans → Ready]
  H --> A
  G --> R[Coins ★ reputation] --> U[Upgrades, decorations, staff, new hotels]
```

## Game modes
| Mode | Description |
|---|---|
| Hotel Manager | 100 guided campaign missions (see `MISSION_DESIGN.md`) |
| Free Roleplay | The cutaway hotel with every unlocked character. Drag them anywhere, ride the elevator, switch lights and curtains, open doors. No goals |
| Hotel Makeover | Decorate any room, lobby, restaurant or garden with unlocked furniture |
| Holiday Story | 10 short illustrated story chapters that follow one family through their stay, with sequential objectives and narration |
| Hotel Challenge | Optional short challenges. A relaxed timer can be switched on, and running out only says "Great try!" |

## Economy (deliberately simple)
* **Coins**: earned from checkouts (10–30), served requests (+3), finished chores (+2) and missions (20–80). Spent on upgrades (60–300), staff (40–120) and premium decorations.
* **Stars**: +3 per mission, +1 per very-happy checkout. Stars unlock decorations, upgrades and hotels and are never spent.
* **Reputation** 0–100, shown as a 1–5 heart rating. It rises with happy guests and finished maintenance and never drops below its current level by more than a small amount.

## Hints instead of penalties
Every refused action returns a `Hint` such as `roomNotReady`, `wrongRoom`, `needTowels`, `wrongItem`, `trolleyEmpty`, `occupied` or `noKey`. The UI wiggles the target, plays a soft "boop" and shows a picture bubble (for example a towel with a question mark). If voice is on it is also spoken ("We need fresh towels! Let's visit the laundry.").

## Audio
* Music: a gentle music-box loop (original, synthesized).
* SFX: reception bell, entrance door, footsteps, elevator ding, trolley rolling, cleaning swish, water running, bed fluff, washing machine hum, plate clink, splash, happy chirp, coin, success jingle, soft boop for hints.
* Toggles: Master mute, Music, Sound effects, Voice (TTS narration).

## Child safety
No ads, no in-app purchases, no network calls, no accounts, no chat and no personal data. Settings sit behind a parental gate (a multiplication question with number buttons). There are no external links. Pool scenes always show a lifeguard and arm floaties, and spa treatments are limited to towels, slippers, music and foot baths.
