# Animation Specification

## Architecture
* **Character rig**: `CharacterPainter(character, pose, phase)` draws a species rig from primitives (head, ears, body, arms, legs, tail, outfit, accessory). `phase ∈ [0,1)` drives the cycle. `AnimatedCharacter` owns one `AnimationController` (repeat) and repaints only its painter via `CustomPaint(painter: …, repaint: controller)`.
* **Pose cycles**

| Pose | Cycle | Motion |
|---|---|---|
| idle | 2.4 s | breathing scale 1→1.02, blink at 0.9 |
| walk | 0.8 s | leg swing ±20°, body bob 3 px, arm swing |
| waiting | 3 s | foot tap, look sideways |
| greeting | 1 s | arm wave ±30° |
| happy | 0.6 s | hop 8 px, closed-eye smile |
| confused | 2 s | head tilt ±8°, "?" bubble |
| sleeping | 3 s | eyes closed, "z" float |
| eating | 0.8 s | arm to mouth, cheek puff |
| swimming | 1.4 s | body in water ring, arm paddle, ripple rings |
| celebrating | 0.7 s | both arms up, confetti |
| carrying | 0.8 s | walk with suitcase held |
| checkingOut | 1 s | wave + suitcase |

* **Movement**: `WalkingActor` tweens a character's position (`TweenAnimationBuilder<Offset>`, 120 px/s, ease-in-out) while showing `walk`, then switches to the target pose.
* **Hotel props**: reception bell (scale bounce + ring arc), door (perspective `Transform` 0→70° over 400 ms), elevator (doors slide apart 300 ms, cabin slides between floors 700 ms), key hand-over (drag + bounce into the paw), trolley (wheel rotation tied to x position, 2 px bounce), curtains (scaleX 1→0.35), lights (warm radial glow fade 300 ms).
* **Housekeeping**: rubbish arcs into the bin (300 ms), cloth swipe trail, blanket smoothing (painter morph 0→1), pillow pop, towel slide onto rail, sparkle burst.
* **Restaurant**: plate slide to table, juice glass fill (clip height 0→1), steam wisps, plates stacked away.
* **Pool**: water ripples (`WaterPainter`, 3 sine layers, 4 s loop), swimmers bob, floating toys drift, splash droplets.
* **Laundry**: washing-machine drum spin with bubbles, dryer tumble, towel fold (scaleY flip).
* **Rewards**: `RewardBurst` (stars and coins fly to the top-bar counters along a quadratic curve, 900 ms), mission complete banner (elastic scale), upgrade (hammer swing ×3 + dust puff + sparkles), area unlock (padlock shake → open → confetti).
* **Transitions**: area change = page-curl-free crossfade + 4 % zoom (350 ms). Night = indigo overlay + moon rising (1.2 s), then sunrise.

## Rules
* Every `AnimationController` is created in `initState` with `vsync: this` and disposed in `dispose`. This is covered by the widget tests, which check `tester.takeException()` after unmounting.
* Use repeating controllers only for visible elements. Off-screen routes are disposed by the router.
* Painters are pure (`shouldRepaint` compares inputs), so static layers don't repaint during animation (`RepaintBoundary`).
* Respect `MediaQuery.disableAnimations`, which shortens loops to static poses.
