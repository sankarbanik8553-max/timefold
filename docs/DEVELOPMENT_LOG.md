# Development Log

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
