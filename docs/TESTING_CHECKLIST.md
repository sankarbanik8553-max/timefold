# Testing Checklist

## What has actually been tested

**Roblox Studio was not available while this build was made. Nothing has been run in Roblox.**

These offline checks were run and passed in the development container:

| Check | Command | Result |
|---|---|---|
| Pure-logic unit tests (33) — config validation, save sanitize/migrate, sequence and set puzzles, switching rules, rate limiter, level overlap | `tools/luau-runner/target/release/luau-runner tests/run.luau` | 33 passed, 0 failed |
| Cross-reference check — require paths, remote names, dialogue ids, hint ids | `python3 tools/check_project.py` | OK |
| Formatting | `stylua --check src tests` | Clean |
| Lint | `selene src tests` | 0 errors, 0 warnings |
| Rojo build | `rojo build default.project.json -o build/Timefold.rbxlx` | Built |

Limits of these checks:
- The Luau runner is plain Luau, not Roblox. Engine APIs (`Instance`, `DataStoreService`, physics, UI) are never executed.
- Selene used a minimal hand-written Roblox standard library, so it does not catch wrong API names or property types.
- No Luau type checker (`luau-analyze`) was available.

## APIs and behaviour most likely to need fixes in Studio

- `Enum.Font.Bodoni` for the title font
- `ScreenGui.ScreenInsets = CoreUISafeInsets`
- Wedge orientation in the triangle rune
- `CanvasGroup` banner fade
- `Player:LoadCharacterWithHumanoidDescription` with `CharacterAutoLoads = false`
- Overriding the default ControlModule movement (side-view X-only)
- Lane lock feel at Z = 0
- Camera bounds for Level 1
- DataStore session lock across two servers

## Manual test pass for Level 1 (to do in Studio)

Mark each with ✅ / ❌ and a note.

### Start-up
- [ ] Output shows no errors on Play
- [ ] Main menu appears; camera drifts over the forest
- [ ] Unpublished place shows "Saving is unavailable" note
- [ ] New Game spawns Aaron at the first checkpoint, facing right

### Movement and camera
- [ ] Left/right moves along X only; no drift on Z
- [ ] Jump clears the fallen log
- [ ] Run (Shift / L3 / RUN toggle) is faster
- [ ] Camera follows smoothly, leads in the direction of movement, stays in bounds
- [ ] Falling into the chasm respawns at the last checkpoint

### Time Core
- [ ] Shift and Echo are refused before the Time Core is picked up
- [ ] Hold E at the pedestal: Core is granted, dialogue plays, HUD panel appears
- [ ] Q switches Present ↔ Past; colour grade changes; HUD label updates
- [ ] Past: ancient bridge is solid; Present: bridge is a ghost and planks hang
- [ ] Shift refused (with message) when standing inside something that would become solid
- [ ] F shows echo traces for 6 s; HUD bar drains; cooldown respected

### Puzzle
- [ ] Inscription stone gives the clue
- [ ] Runes visible only in the Past
- [ ] Echo numerals II / III / I visible only in Past + Echo
- [ ] Wrong order resets with the "wrong" dialogue
- [ ] Activating Triangle → Circle → Square opens the gate; gate stays open after respawn and rejoin

### Progression and saving
- [ ] Checkpoints activate only going forward; notification shows
- [ ] Memory fragment only interactable during Echo Sight; counts as discovery
- [ ] Exit is refused if the puzzle is not solved
- [ ] Exit completes the level; outro plays; Level Complete panel shows
- [ ] Continue restores level, checkpoint, Time Core and solved gate after rejoin (published place)
- [ ] Settings persist after rejoin

### Characters
- [ ] Characters panel shows Aaron active; others locked with "joins in Level N"
- [ ] Switch button refused away from a checkpoint

### Level 2 — Roots of the Past
- [ ] Continue after finishing Level 1 starts Level 2 at its own location (no overlap with Level 1)
- [ ] Camera stays inside Level 2 bounds
- [ ] Grove: route Past stump → pillar → Present trunk → pillar → Past root bridge works at walk speed
- [ ] Falling in the grove sends you back to the start checkpoint within about a second
- [ ] Seals: Echo Sight in the Present shows handprints on stones 2, 4, 5
- [ ] Any order of 2, 4, 5 opens the root gate; a decoy clears lit seals with the "wrong" line
- [ ] Pressing a stone in the Past shows "only responds in the Present"
- [ ] Exit refused before the seals are solved; completes the level after

### Aerin (Studio test unlock on)
- [ ] Characters panel shows Aerin as Available in Studio
- [ ] Switch to Aerin at Checkpoint 3: HUD shows NATURE panel, touch button reads GROW, ECHO hidden
- [ ] Switching in the Past returns the world to the Present; Q does not Time Shift as Aerin
- [ ] Aerin has no Time Core glow on her wrist
- [ ] "Grow" hint appears near the sleeping roots only as Aerin
- [ ] Q near the first bud grows the vine ladder; ladder is climbable
- [ ] Q on the ledge near the second bud grows the root bridge; memory fragment can be taken
- [ ] Q with no bud nearby shows "No sleeping plant close enough"
- [ ] Growth stays after switching back to Aaron and after a respawn
- [ ] Switch counter toast counts down (3 per level); 4th switch refused
- [ ] Replaying a level starts as Aaron
- [ ] With the test unlock off (or on a live server), Aerin stays locked

### Devices
- [ ] Keyboard + mouse
- [ ] Gamepad (Studio emulator or real controller)
- [ ] Touch (Studio device emulator: phone and tablet), buttons not hidden by notch
- [ ] Large text setting scales UI; camera zoom and reduced motion take effect

### Security (Studio command bar, client side)
- [ ] Firing `RequestTimeShift` rapidly is rate-limited
- [ ] Firing `StartGame` with a level not yet reached is refused
- [ ] Firing `RequestCharacterSwitch` for a locked character is refused
