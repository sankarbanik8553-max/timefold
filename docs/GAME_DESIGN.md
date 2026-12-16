# Game Design

## Pitch

A cinematic side-view 3D adventure on Roblox. Aaron finds the **Time Core**, an ancient Chronari
device that lets him see and move between the world's **Present** and its **Past**, and follows the
trail of the **Great Fracture** across eight regions to restore the natural flow of time.

## Pillars

1. **The world changes, not the hero.** Puzzles are solved by changing *when* you are, not by fighting.
2. **Read the world.** Clues live in the environment: ruins, echoes, inscriptions.
3. **Cinematic but readable.** Side-view framing, strong silhouettes, clear foreground/background.
4. **Everyone can finish.** Aaron alone can complete every mandatory level; companions add options.
5. **Fair on every device.** Same game on touch, keyboard and gamepad.

## Core loop

Explore → notice something impossible → Time Shift or Echo Sight to understand it → act (interact,
traverse, combine) → checkpoint → story beat → next space.

## Abilities

| Ability | Owner | Status | Behaviour |
|---|---|---|---|
| Time Shift | Aaron | Implemented | Toggle Present ↔ Past (0.6 s cooldown). Objects from the other time become ghosts with no collision. Refused if it would trap the player inside geometry. |
| Echo Sight | Aaron | Implemented | 6 s reveal of echoes: traces, footprints, numerals, memories (2 s cooldown). |
| Nature Manipulation | Aerin | Milestone 3 | Grow / move vines, roots and platforms. |
| Temporal Control | Kael | Milestone 3 | Slow or freeze local time on objects. |
| Tech Manipulation | Nyra | Milestone 3 | Power, repair and redirect Chronari machines. |

## Character switching rules

- Only at an active checkpoint (within 14 studs).
- Only to unlocked characters (Aerin from Level 3, Kael from Level 6, Nyra from Level 10).
- At most **3 switches per level**.
- Switching never resets puzzle progress.
- Every refusal gives a clear message.
- All checks are done on the server.

## Structure

20 levels across 8 regions (4 + 2 + 2 + 3 + 2 + 2 + 3 + 2). See [LEVEL_DESIGN.md](LEVEL_DESIGN.md).

## Failure and checkpoints

No lives or health in the current design. Falling below the level or into a hazard respawns the
player at the last checkpoint with solved puzzles kept. Checkpoints activate only when moving forward.

## Camera

Fixed side view from +Z, 40° field of view, lookahead in the movement direction, smoothing, level
bounds. A reduced-motion setting makes it steadier. Scripted shots are available for story moments.

## UI

Main menu (Continue, New Game, Replay, Settings, Credits), HUD (character card, Time Core state,
Echo timer, Menu), dialogue box, toasts, pause, settings, character select, level complete.
Touch players get SHIFT / ECHO / RUN buttons.

## Out of scope unless approved

Combat, enemies, bosses, multiple endings, upgrade economies, RPG levelling — see
[FEATURE_CHECKLIST.md](FEATURE_CHECKLIST.md) section B.
