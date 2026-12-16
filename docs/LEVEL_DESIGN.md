# Level Design

## Level list (canon: 20 levels, 8 regions, 4+2+2+3+2+2+3+2)

| # | Region | Level | Introduces | Recruits | Built |
|---|---|---|---|---|---|
| 1 | Ancient Forest | The Whispering Grove | Movement, jump, interact, Time Shift, Echo Sight | | Greybox |
| 2 | Ancient Forest | Roots of the Past | Time-state platforms, echo clues | | Greybox |
| 3 | Ancient Forest | The Keeper of Leaves | Nature Manipulation | Aerin | |
| 4 | Ancient Forest | Heart of the Grove | Combined puzzles | | |
| 5 | Sunken Ruins | Drowned Steps | Moving platforms, water puzzles | | |
| 6 | Sunken Ruins | The Frozen Hour | Temporal Control, switching | Kael | |
| 7 | Crystal Canyons | Resonant Hollow | Energy puzzles | | |
| 8 | Crystal Canyons | Shattered Span | Multi-step puzzles, optional routes | | |
| 9 | Abandoned City | Silent Avenues | Mechanical systems | | |
| 10 | Abandoned City | The Engineer | Tech Manipulation, energy redirection | Nyra | |
| 11 | Abandoned City | Transit of Ghosts | Character-based solutions | | |
| 12 | Echo Caverns | Hall of Voices | Advanced Echo Sight, memory puzzles | | |
| 13 | Echo Caverns | The Last Recording | Echo sequences | | |
| 14 | Temporal Peaks | Storm of Hours | Advanced Time Shift, platforming | | |
| 15 | Temporal Peaks | The Broken Summit | Combined abilities | | |
| 16 | Time Lab | Archive of the Chronari | Advanced machinery | | |
| 17 | Time Lab | Containment | Combined character puzzles | | |
| 18 | Time Lab | The Engine Room | Engine mechanics | | |
| 19 | Final Timeline | Where Timelines Meet | Overlapping states | | |
| 20 | Final Timeline | The Keeper | Final confrontation | | |

Level names are working titles in `LevelConfig.luau` and can be changed.

## Rules for every level
- Aaron alone can finish it; companion abilities only open optional routes or shortcuts.
- One new idea at a time, taught safely before it's tested.
- A checkpoint before every puzzle and after every hard jump.
- All play happens on the lane at Z = 0; scenery goes in front (+Z) and behind (−Z).

## Level 1 — The Whispering Grove (greybox)

Layout runs left to right along X, ground top at Y = 0. Camera bounds X −6…226, Y 4…40.

| X | Beat | Teaches |
|---|---|---|
| 0 | Start checkpoint; intro dialogue | Move |
| ~32 | Fallen log | Jump |
| ~50–60 | Ruin step and platform | Jump timing |
| 72 | Shrine with Time Core on a pedestal (hold E) | Interact |
| 86 | Checkpoint 2 | |
| 94–134 | Chasm: Present has broken hanging planks; the Past has a stone bridge | **Time Shift** |
| 140 | Checkpoint 3 (far side) | |
| 150 | Inscription stone: "Only those who see what was may pass." | Read the world |
| 158 | Present-only echo of a Chronari researcher | **Echo Sight** |
| 160–172 | Runes Circle, Square, Triangle (Past only) with echo numerals II, III, I | Combine both abilities |
| 180 | Gate: Present has a root wall; the Past has a sealed gate that opens when solved | Puzzle payoff |
| 193–200 | Moss rock and high ledge; memory fragment visible only with Echo Sight | Optional discovery |
| 222 | Exit portal (needs Time Core + solved gate); outro | |

**Puzzle:** `L1_ChronariGate` — activate the runes (E / X / tap) in the order the echoes show:
**Triangle → Circle → Square**, in the Past. A wrong rune resets the sequence with feedback.

## Level 2 — Roots of the Past (greybox)

World X origin 1000; local x below. Camera bounds local −6…254, Y 4…40.

| x | Beat | Teaches |
|---|---|---|
| 0 | Start checkpoint; intro dialogue | |
| 28–40 | Hint + Aaron line about the grove | |
| 40–106 | Sunken grove over a drop: **Past stump** (44–52) → **pillar** (60) → **Present trunk** (68–76) → **pillar** (84) → **Past root bridge** (91–102) | **Time-state platforms**: stand on a pillar (both times), shift, then jump |
| 112 | Checkpoint 2 | |
| 120 | Inscription: "Three hands closed the way. Their warmth remains." | |
| 130–158 | Five moss stones; Echo Sight in the Present shows handprints on stones 2, 4 and 5 | **Echo clues** |
| 162 | Echo of a Chronari keeper | |
| 172 | Root gate (same in both times) opens when the three seals are pressed | Puzzle payoff |
| 182 | Checkpoint 3 | |
| 196–238 | **Optional Aerin route:** sleeping roots (Aaron can only examine them); bud at 199 grows a vine ladder to a ledge (204–222, y 12); bud at 219 grows a root bridge to an alcove (234–242) with a memory fragment | Nature Manipulation |
| 250 | Exit (needs Time Core + seals solved); outro | |

**Puzzle:** `L2_RootSeals` (Set) — press Stone2, Stone4 and Stone5 in any order, in the Present.
Pressing a decoy clears the lit seals. Pressing in the Past shows "only responds in the Present".

**Aerin route on first play:** Aerin joins in Level 3, so on a first playthrough the route is closed
(Aaron gets a line about the roots being asleep). It opens on replay. In Studio, the test unlock
allows switching to Aerin at Checkpoint 3.

## Tag reference (for hand-built levels)

| Tag | Attributes |
|---|---|
| `TF_Temporal` | `TemporalState` = `Present` / `Past` |
| `TF_Echo` | optional `TemporalState` |
| `TF_Checkpoint` | `CheckpointId`, `LevelId`, `Order` |
| `TF_HintZone` | `HintId`, optional `RequiresTimeCore` |
| `TF_Hazard` | — (respawn on touch) |
| `TF_LevelExit` | `LevelId`, optional `RequiresTimeCore` |
| `TF_Interactable` | `InteractId`, `PuzzleId`, `PuzzleRole`, `RequiresState`, `RequiresTimeCore` |
| `TF_PuzzleDriven` | `PuzzleId`, plus `HideWhenSolved` / `ShowWhenSolved` |
| `TF_Growable` | `GrowId`, `LevelId` (grown geometry: `TF_PuzzleDriven`, `PuzzleId = Growth:<GrowId>`, `ShowWhenSolved`, `TF_ForcedHidden = true`) |
| `TF_HintZone` | also optional `RequiresCharacter` |
