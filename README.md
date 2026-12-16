# TIMEFOLD — The World That Changes

A cinematic side-view 3D adventure for **Roblox**, written in **Luau** and managed with **Rojo**.

> **Status: Milestone 3 in progress (v0.3.0-prototype).**
> Levels 1 and 2 of the Ancient Forest are built as greyboxes: *The Whispering Grove* (Time Core,
> Time Shift, Echo Sight, rune gate) and *Roots of the Past* (time-state platforms, echo-clue seal
> puzzle). Aerin's Nature Manipulation works, with an optional Aerin-only route in Level 2.
> **This build has not been opened or tested in Roblox Studio.** The code was written and checked
> in an environment without Studio. Read [`docs/TESTING_CHECKLIST.md`](docs/TESTING_CHECKLIST.md)
> before treating anything as working. The game is **not published**.

## Opening the project

You need [Rojo](https://rojo.space) 7.x (the project was built with 7.8.0) and Roblox Studio.

**Option A — open the prebuilt place file**

```bash
rojo build default.project.json -o build/Timefold.rbxlx
```

Then open `build/Timefold.rbxlx` in Roblox Studio and press **Play**.

**Option B — live sync while editing**

```bash
rojo serve
```

In Studio, install the Rojo plugin, open an empty Baseplate, click **Connect** in the Rojo panel.
Delete the default `Baseplate` part after syncing (the level builds its own ground).

### Manual Studio settings

| Setting | Where | Why |
|---|---|---|
| Avatar type **R15** | Game Settings → Avatar | Characters are built from `HumanoidDescription`; R15 recommended. |
| **Enable Studio Access to API Services** | Game Settings → Security | Needed for DataStores in Studio. Without it the game runs in memory-only mode and says saving is unavailable. |
| Publish the place | File → Publish to Roblox | DataStores only work in a published place. |
| Audio IDs | `src/shared/Config/AudioConfig.luau` | Every ID is deliberately empty. Add audio you own or have licensed. |
| Studio test unlock | `GameConfig.Debug.UnlockAllCharactersInStudio` | On by default, **Studio only**: lets you switch to Aerin, Kael and Nyra before their levels exist. Never saved; ignored on live servers. |

## Controls

| Action | Keyboard | Gamepad | Touch |
|---|---|---|---|
| Move | A / D, ← / → | Left stick | Thumbstick |
| Jump | Space | A | Jump button |
| Run | Left Shift (hold) | L3 | RUN toggle |
| Interact | E | X | Tap the prompt |
| Time Shift (Aaron) / Grow (Aerin) | Q | L1 | SHIFT / GROW button |
| Echo Sight | F | R1 | ECHO button |
| Menu | M | Start | Menu button |

## Repository layout

```
default.project.json     Rojo tree (shared → ReplicatedStorage, server → ServerScriptService, client → StarterPlayerScripts)
src/shared/              Config, pure logic, networking, temporal visuals (used by both sides)
src/server/              Services (authoritative game state) and World builders (greybox levels)
src/client/              Controllers (input, movement, camera, time core, UI) and UI modules
tests/run.luau           Pure-logic unit tests (run outside Roblox)
tools/luau-runner/       Small Rust + mlua Luau runner used for the tests
tools/check_project.py   Static checks: require paths, remote names, dialogue / hint ids
docs/                    Design and technical documentation
```

## Checks you can run without Studio

```bash
cargo build --release --manifest-path tools/luau-runner/Cargo.toml
```

```bash
tools/luau-runner/target/release/luau-runner tests/run.luau
```

```bash
python3 tools/check_project.py
```

```bash
stylua --check src tests
```

```bash
selene src tests
```

These cover pure logic, formatting, lint and cross-references only. They do not run the game.

## Documentation

- [Game design](docs/GAME_DESIGN.md)
- [Story bible](docs/STORY_BIBLE.md)
- [Character bible](docs/CHARACTER_BIBLE.md)
- [Level design](docs/LEVEL_DESIGN.md)
- [Technical architecture](docs/TECHNICAL_ARCHITECTURE.md)
- [Feature checklist](docs/FEATURE_CHECKLIST.md) — canon features vs proposed expansions
- [Testing checklist](docs/TESTING_CHECKLIST.md)
- [Development log](docs/DEVELOPMENT_LOG.md)

## Assets and licensing

All geometry is built from Roblox primitive parts in code. No third-party models, textures, fonts,
music or sound are included. Fonts are Roblox built-in `Enum.Font` values.
