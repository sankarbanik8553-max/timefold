# Feature Implementation Checklist

Legend: ✅ code written (Studio test pending) · 🟡 partial · ⬜ not started · 🔒 proposed, needs approval

"Code written" means it exists and passed the offline checks described in
[TESTING_CHECKLIST.md](TESTING_CHECKLIST.md). **Nothing here has been run in Roblox Studio yet.**

## A. Canon features (from the master prompt)

### Foundation — Milestone 1
| Feature | Status | Notes |
|---|---|---|
| Rojo project structure | ✅ | `default.project.json` |
| Config system (game, characters, abilities, levels, puzzles, dialogue, hints, controls, audio) | ✅ | Validated by `ConfigValidator` |
| Side-view movement (walk, run, jump, lane lock) | ✅ | Feel needs tuning in Studio |
| Cinematic side-view camera | ✅ | Lookahead, smoothing, bounds, reduced motion |
| Interaction system (ProximityPrompt) | ✅ | Server re-validates distance |
| Main menu (Continue, New Game, Replay, Settings, Credits) | ✅ | |
| Settings (music / SFX volume, camera zoom, reduced motion, large text) | ✅ | Saved per player |
| Mobile / desktop / controller input | ✅ | Touch buttons SHIFT / ECHO / RUN |
| DataStore save with session lock and failure handling | ✅ | Must be tested in a published place |
| Server validation + rate limiting on all remotes | ✅ | |
| Checkpoints | ✅ | Forward-only, saved |

### Time Core — Milestone 2
| Feature | Status | Notes |
|---|---|---|
| Time Core pickup (story moment) | ✅ | Level 1 shrine |
| Time Shift (Present ↔ Past), per player | ✅ | Refused if it would trap the player in geometry |
| Echo Sight (reveal hidden traces, timed) | ✅ | 6 s, 2 s cooldown |
| Environmental puzzle: Chronari gate rune sequence | ✅ | Needs Past + Echo Sight to read the order |
| Story sequence (intro, Core found, gate, memory, outro) | ✅ | Text dialogue; no voice |
| Level complete screen + progression | ✅ | |

### Characters and switching — Milestone 3
| Feature | Status | Notes |
|---|---|---|
| Aaron playable with signature look | 🟡 | Greybox look via HumanoidDescription + parts |
| Recruitment: Aerin L3, Kael L6, Nyra L10 | 🟡 | Unlock logic done; levels not built. Studio-only test unlock for testing |
| Switching rules (checkpoint only, unlocked, max 3 per level, no puzzle reset) | ✅ | Server-validated, unit-tested |
| Character select panel with lock reasons | ✅ | |
| Aerin — Nature Manipulation | ✅ | Grow buds into vine ladder / root bridge; server-validated |
| Primary ability input per character | ✅ | Q / LB / touch button: SHIFT for Aaron, GROW for Aerin |
| Companions see only the Present; fresh levels start as Aaron | ✅ | |
| Kael — Temporal Control | ⬜ | |
| Nyra — Tech Manipulation | ⬜ | |

### Content
| Feature | Status | Notes |
|---|---|---|
| Level 1 The Whispering Grove | 🟡 | Greybox, playable path; art pass needed |
| Level 2 Roots of the Past | 🟡 | Greybox: time-state platforms, echo-clue seal puzzle, optional Aerin route |
| Levels 3–20 | ⬜ | Names, objectives and story are in `LevelConfig` |
| Set puzzle kind (any order, decoys) | ✅ | Unit-tested |
| Replay any completed level from the menu | ✅ | |
| 8 regions with distinct palettes | 🟡 | Lighting presets in config; only Ancient Forest used |
| The Keeper revealed gradually | 🟡 | One unnamed whisper at end of Level 1 |
| Aaron's ancestry kept hidden early | ✅ | Not mentioned anywhere in Level 1 |
| Music, SFX, ambience | ⬜ | System ready, IDs empty — needs licensed or original audio |
| Final art: models, textures, VFX | ⬜ | |

## B. Proposed expansions from the visual board (not canon — not implemented)

These appear in the visual bible but are not in the master prompt, or would change it.
Each needs your approval before any work starts.

| Proposal | Status | Fit / risk |
|---|---|---|
| Time Resonance ability | 🔒 | New ability; would need a canon owner |
| Temporal Rewind | 🔒 | Could overlap with checkpoints and Kael's Temporal Control |
| Enemy: Time Wraith | 🔒 | Master prompt has no combat system |
| Enemy: Chronari Drone | 🔒 | Same |
| Enemy: Fracture Beast | 🔒 | Same |
| Enemy: Temporal Sentinel | 🔒 | Same |
| Boss: The Warden | 🔒 | Needs a combat or puzzle-boss design |
| Boss: Echo Guardian | 🔒 | Could work as a puzzle boss using Echo Sight |
| Boss: Collapsed Core | 🔒 | Possible fit for a Fractured Spire level |
| Multiple ending choice | 🔒 | Changes the story canon |
| New Game+ | 🔒 | Low risk; after the main story is complete |
| Time Shard upgrades | 🔒 | Adds an economy; affects balance |
| Data Logs (collectible lore) | 🔒 | Low risk; Level 1 discoveries are a natural base |
| Hidden rooms | 🔒 | Low risk |
| Achievement badges | 🔒 | Low risk; needs badge assets created on Roblox |
| Character "Lv." levelling shown in HUD mockup | 🔒 | Adds RPG progression not in canon |

### Corrections noted from the visual board
- The board's level count text (4+2+2+3+3+2+2+3+2) does not match canon. The master prompt is
  followed: 20 levels across 8 regions, **4+2+2+3+2+2+3+2**.
- Some chapter numbers on the board are mislabelled; `LevelConfig` follows the master prompt.
