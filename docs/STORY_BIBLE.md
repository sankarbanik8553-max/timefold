# Story Bible

> Canon source: the master prompt. Changes to canon need approval.

## Premise

Long ago the **Chronari**, an advanced civilisation, learned to study and shape time. Their
experiments ended in the **Great Fracture**, a catastrophe that broke the flow of time across the
world and left places stuck between moments. The Chronari vanished. Their **Time Cores** were lost.

Aaron, an explorer, follows a strange light into an ancient forest and finds a Time Core. It lets
him see and move between what is and what was. Following its trail, he gathers allies and uncovers
what really caused the Fracture, who kept the experiment running, and how to restore time.

## Rules of time (in-game)

- The **Present** is the broken world as it is now. The **Past** is the same place before the Fracture.
- Time Shift moves Aaron's perception and presence between them. Only some things differ.
- **Echoes** are traces left by strong moments; Echo Sight shows them briefly.

## Secrets and reveal pacing

| Secret | Hint first | Full reveal |
|---|---|---|
| Someone is watching the Time Core | Level 1 outro whisper ("Another Core has woken.") | Level 4 |
| The Fracture was not simply an accident | Level 13 | Level 14 |
| The experiment continued after the Fracture | Level 11 records | Level 15 |
| Aaron's ancestry | **Do not hint before Chapter 7** | Level 17 |
| The Keeper's identity and intentions | Small, unnamed signs from Level 1 | Level 18, confrontation Level 20 |

## Arc by region

1. **Ancient Forest (1–4)** — Aaron finds the Time Core, meets Aerin, learns someone else is watching.
2. **Sunken Ruins (5–6)** — A drowned settlement; Kael is found in a temporal anomaly and recognises the Core.
3. **Crystal Canyons (7–8)** — Chronari energy experiments and a failed stabilisation test.
4. **Abandoned City (9–11)** — A city frozen mid-day; Nyra joins; records of a scientist who would not stop.
5. **Echo Caverns (12–13)** — Memories of the hours before the Fracture and its true cost.
6. **Temporal Peaks (14–15)** — The Fracture was not an accident; the experiment went on.
7. **Time Lab (16–18)** — The Chronari archive, Aaron's ancestry, the Keeper revealed.
8. **Final Timeline (19–20)** — Overlapping realities; confront the Keeper; restore time.

## Level 1 script summary (implemented as text dialogue)

- **Intro:** Aaron notices a light deep in the forest.
- **Core found:** "What was, is. What is, was. The Core remembers both." The forest flickers.
- **Bridge seen:** Aaron sees a bridge that isn't there in the Present.
- **Gate inscription:** "Only those who see what was may pass." — the rune order is only seen through echoes of the Past.
- **Gate wrong / open:** feedback for the sequence puzzle.
- **Memory:** a Chronari researcher's echo.
- **Outro:** Aaron steps through; an unseen voice: *"Another Core has woken. Interesting."*

## Level 2 script summary

- **Intro:** paved road under the roots; "half this ground isn't here anymore — or isn't here yet."
- **Seal inscription:** "Three hands closed the way. Their warmth remains."
- **Seals wrong / open:** feedback for the set puzzle; the roots pull back "like they remember being told to."
- **Sleeping roots:** Aaron notices living roots he can't wake (sets up Aerin without naming her).
- **Memory (Aerin route):** a market day, lanterns on bridges; "This forest was a city."
- **Outro:** "Something stopped them mid-step." (the Great Fracture, not yet named)

Dialogue lives in `src/shared/Config/DialogueConfig.luau`.
