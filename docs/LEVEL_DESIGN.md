# Level Design

## Level list (canon: 20 levels, 8 regions, 4+2+2+3+2+2+3+2)

| # | Region | Level | Introduces | Recruits | Built |
|---|---|---|---|---|---|
| 1 | Ancient Forest | The Whispering Grove | Movement, jump, interact, Time Shift, Echo Sight | | Greybox |
| 2 | Ancient Forest | Roots of the Past | Time-state platforms, echo clues | | |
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
