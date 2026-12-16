# Development Log

## 2026-12-16 — v0.3.0-prototype: Milestone 3 start (Aerin, Level 2)

**Environment:** same container, still no Roblox Studio. Nothing below has been run in Roblox.

### Done
- Aerin's **Nature Manipulation**: `NatureService` (server) + `NatureController` (client). The
  primary ability input now belongs to the active character (Aaron: Time Shift, Aerin: Grow).
- Switching to a companion returns the world to the Present and ends Echo Sight; only Aaron wears
  the Time Core; fresh level starts always begin as Aaron. Switch toast shows switches left.
- **Level 2, Roots of the Past** (greybox) at world X 1000: time-state platform grove, echo-clue
  seal puzzle, root gate, optional Aerin route (vine ladder + root bridge to a memory fragment).
- New **Set** puzzle kind (any order, decoys reset) with unit tests.
- `World/Kit.luau` shared level pieces with per-level origin; validator rejects overlapping levels.
- Main menu replays any completed built level. "Only responds in the Present/Past" feedback.
- Studio-only character test unlock (never saved).

### Decisions
- **Aerin does not appear in Level 2's story.** Canon has her join in Level 3, so the Level 2 route
  is optional and opens on replay. No canon was changed.
- Growth is per level attempt, not saved, like puzzle input progress.

### Open questions for approval
- Switch limit edge case (see GAME_DESIGN "Character switching rules").


## 2026-12-16 — v0.2.0-prototype: Milestones 1 + 2 (foundation, Time Core, Level 1)

**Environment:** Linux container. No Roblox Studio. Tools: Rojo 7.8.0, StyLua 2.7.0, Selene 0.33.0,
and a custom Luau runner (Rust + mlua) for unit tests.

### Done
- Rojo project, config modules, shared constants and remote registry.
- Server services: security, player data (DataStore with session lock), session, progression,
  characters, time, checkpoints, puzzles, levels.
- Client controllers: input, side-view movement, cinematic camera, time core, puzzles, hints,
  effects, audio, UI (main menu, HUD, panels).
- Level 1 *The Whispering Grove* as a code-built greybox, with Time Core shrine, Past-only bridge,
  rune-gate puzzle, echo traces, memory fragment, three checkpoints and an exit.
- Pure-logic modules with 26 unit tests; static cross-reference checker.
- Documentation set and feature checklist (canon vs proposed expansions).

### Decisions
- **Per-player time state** rendered on the client, owned by the server. Keeps co-presence possible
  without one player's shift changing another's world.
- **RemoteEvents only**, so clients cannot hang server threads.
- **Greybox in code** so the level is reviewable as text and rebuildable; hand-built art can replace
  it later by keeping the same tags.
- **No audio IDs** shipped: none were available with clear licensing.
- **Visual-board extras** (enemies, bosses, endings, upgrades, etc.) recorded as proposals only.

### Fixes made during review
- Time Core pedestal moved off the walking lane.
- Puzzle dialogue ids moved from code into `PuzzleConfig`; level intro/outro found by naming convention.
- Settings were being overwritten by every profile snapshot; now applied only on the first one.
- `Enum.Font.Cinzel` (not a Roblox font) replaced with `Bodoni`.
- Non-temporal puzzle objects now react to `TF_ForcedHidden`.

### Not done / next
- Run the [testing checklist](TESTING_CHECKLIST.md) in Studio and fix what fails.
- Art and audio pass for Level 1.
- Milestone 3: Aerin, Kael, Nyra abilities; Levels 2–4 of the Ancient Forest.
