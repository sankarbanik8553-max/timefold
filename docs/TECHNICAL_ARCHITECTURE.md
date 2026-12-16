# Technical Architecture

## Principles

1. **Server is authoritative** for everything that affects progression: Time Core ownership, time
   state, Echo Sight, puzzle input, checkpoints, character switching, level completion, unlocks and
   saving. The client only requests; it never decides.
2. **Data-driven world.** Level objects are tagged with `CollectionService` tags and configured with
   attributes. Systems find objects by tag, so a level built by hand in Studio works the same as the
   code-built greybox.
3. **Config over code.** Characters, abilities, levels, puzzles, dialogue, hints, controls and audio
   live in `src/shared/Config`. Adding a level means adding config and a builder (or a hand-built
   model), not changing services.
4. **Pure logic is separated and tested.** Rules that don't need the engine (`DataSchema`,
   `PuzzleLogic`, `SwitchRules`, `RateLimiter`, `ConfigValidator`) live in `src/shared/Logic` and are
   unit-tested outside Roblox.

## Rojo tree

| Folder | Roblox location |
|---|---|
| `src/shared` | `ReplicatedStorage.Shared` |
| `src/server` | `ServerScriptService.Server` |
| `src/client` | `StarterPlayer.StarterPlayerScripts.Client` |

`Players.CharacterAutoLoads = false`: characters spawn only when a level starts.

## Server

`MainServer.server.luau` creates remotes, validates config (warnings only), then initialises services
in dependency order and finally `PlayerDataService` (so the other services' `ProfileLoaded` handlers
are connected first).

| Service | Responsibility |
|---|---|
| `SecurityService` | Wraps every RemoteEvent handler: type checks, per-player token-bucket rate limits, strike logging. |
| `PlayerDataService` | DataStore load/save with `UpdateAsync` session lock, retries with backoff, sanitize + migrate, autosave, `BindToClose`. On load failure the profile is marked `CanSave = false` so a bad load never overwrites a good save. Unpublished Studio uses memory mode. |
| `SessionService` | Non-persistent per-player state: in-level, level id, time state, cooldowns, echo expiry, puzzle progress, switches used, current checkpoint. |
| `ProgressionService` | All writes to saved progress: start/new game, Time Core grant, checkpoints, solved puzzles, discoveries, unlocks, level completion, settings. Pushes a public snapshot to the client. |
| `CharacterService` | Builds the active character from `HumanoidDescription` + signature parts. Validates switch requests (`SwitchRules` + distance to active checkpoint). |
| `TimeService` | Time Shift and Echo Sight. Requires Time Core, in-level, Aaron active, cooldowns. `Reset` returns to the Present when another character takes over. |
| `NatureService` | Aerin's Nature Manipulation. Requires Aerin active, in-level, cooldown; grows the nearest `TF_Growable` of the current level within range. Growth lasts for the level attempt (kept across respawns and switches). |
| `CheckpointService` | Spawn points, forward-only activation by touch, restore from save. |
| `PuzzleService` | Interactions (Time Core pickup, puzzle inputs, inscriptions, discoveries) with distance, time-state, Time Core and echo checks. Two puzzle kinds: **Sequence** (ordered) and **Set** (any order, decoys reset). Syncs solved and growth state to the client. |
| `LevelService` | Builds levels, starts/replays/continues, respawn, fall reset, exit validation, completion summary, return to menu. |

### World

`World/Builder.luau` is a small greybox toolkit (parts, temporal/echo tagging, prompts, billboards,
motes). `World/Kit.luau` adds level pieces (ground, checkpoints, hint zones, trees, columns,
inscriptions, exits) bound to a level id and an **X origin**, so each level is built in local
coordinates and placed at `LevelConfig` `Origin` (Level 1 at 0, Level 2 at 1000). The validator fails
if two built levels overlap. `World/Atmosphere.luau` sets lighting per chapter. `World/Level1.luau`
and `World/Level2.luau` build the first two levels.

## Client

`MainClient.client.luau` initialises controllers, applies profile snapshots and level events.

| Controller | Responsibility |
|---|---|
| `InputController` | ContextActionService bindings from `ControlsConfig`, device detection (keyboard / gamepad / touch), hint formatting. |
| `MovementController` | Side-view movement: X-axis only, lane lock at Z = 0, run, fall detection. |
| `CameraController` | Scriptable side-view camera with lookahead, smoothing, level bounds, menu drift and scripted shots. Reduced-motion option. |
| `TimeCoreController` | Sends shift / echo requests (Aaron only), refuses a shift that would trap the player inside geometry (`TemporalVisuals.WouldBlock`), applies server-confirmed state. |
| `NatureController` | Sends Aerin's grow request on the primary ability input. |
| `PuzzleController` | Shows lit runes, solved/hidden objects, spinning cores. |
| `HintController` | Contextual hint zones, shown once per attempt. |
| `EffectsController` | Colour grading for Past / Echo, flashes, fades. |
| `AudioController` | Music/SFX/ambience by key; silent while IDs are empty. |
| `UIController` | Main menu, HUD, panels (pause, settings, characters, credits, level complete, confirm), notifications, dialogue. |

## Time Core model

Each player has their own time state. The server owns it; the client renders it:

- `TF_Temporal` objects carry `TemporalState = "Present" | "Past"`. In the matching state they are
  solid and visible. In the other state they become a faint ghost with collision, query and touch off.
- `TF_Echo` objects are visible only while Echo Sight is active (and, if also temporal, only in their state).
- Because the player's character is simulated on their own client, locally setting `CanCollide`
  gives correct per-player collision in single-player and co-presence.
- `TF_ForcedHidden` hides solved puzzle blockers for good.

**Server note:** server-side physics still sees the original geometry. Level exits and pickups are
validated by distance and state on the server, not by touch through temporal geometry.

## Networking

All remotes are `RemoteEvent`s created by the server under `ReplicatedStorage.Remotes`. Names live in
`Constants.Remotes`; `Remotes.Get` asserts the name exists. There are no `RemoteFunction`s, so a
client can never yield the server.

| Client → Server | Server → Client |
|---|---|
| ClientReady, StartGame, RequestTimeShift, RequestEchoSight, RequestCharacterSwitch, RequestNatureGrow, UpdateSettings, ReturnToMenu | ProfileSnapshot, TimeStateChanged, EchoSightChanged, PuzzleStateChanged, PlayDialogue, ShowHint, Notify, LevelStarted, LevelCompleted, Respawned |

Interaction uses `ProximityPrompt.Triggered` on the server, which Roblox already authenticates; the
service re-checks distance and conditions.

## Save data (schema v1)

```
SchemaVersion, Started, CurrentLevel, CompletedLevels{[id]=true}, UnlockedCharacters{[id]=true},
ActiveCharacter, HasTimeCore, Checkpoint{LevelId, CheckpointId}, SolvedPuzzles{[id]=true},
Discoveries{[id]=true}, Settings{MusicVolume, SfxVolume, ...}
```

`DataSchema.Sanitize` rebuilds a clean record from anything loaded: unknown keys dropped, types
checked, numbers clamped, Aaron always unlocked. `Migrate` upgrades older schema versions.
`ToPublic` hides puzzle answers from the client snapshot.

## Character abilities

The primary ability input (action `TimeShift`: Q / LB / touch button) belongs to the active
character: Time Shift for Aaron, Grow for Aerin. Kael and Nyra will use the same slot. Each ability
has a server service that checks the active character, and a client controller that only sends the
request. Only Aaron carries the Time Core: switching to anyone else returns the world to the Present.
Fresh level starts always begin as Aaron.

Growable plants use the same public-state path as puzzles: a bud tagged `TF_Growable` (`GrowId`,
`LevelId`) and grown geometry tagged `TF_PuzzleDriven` with `PuzzleId = "Growth:<GrowId>"`,
`PuzzleRole = "ShowWhenSolved"` and `TF_ForcedHidden = true` until it grows.

**Studio test unlock:** `GameConfig.Debug.UnlockAllCharactersInStudio` makes every character
switchable when `RunService:IsStudio()` is true. It is applied in memory by
`ProgressionService.EffectiveUnlocks` and never written to the save.

## Adding a level

1. Set `Built = true`, `Origin` and `CameraBounds` in `LevelConfig` (bounds in world X).
2. Add `World/Level<N>.luau` using `Kit` (or hand-build `Workspace.Levels.Level_<N>` and tag it).
3. Add puzzles to `PuzzleConfig`, dialogue sequences `L<N>_Intro` / `L<N>_Outro` to `DialogueConfig`.
4. Tag: one `TF_Checkpoint` with `Order = 1` (start), a `TF_LevelExit`, plus temporal / echo objects.
5. Run `tests/run.luau` (ConfigValidator) and `tools/check_project.py`.
