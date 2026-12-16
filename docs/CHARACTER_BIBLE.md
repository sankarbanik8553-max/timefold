# Character Bible

> The four playable characters are canon. No characters are added or changed without approval.
> Aaron must be able to complete every mandatory level alone.

## Aaron — The Time Explorer
- **Role:** Main protagonist. Always available.
- **Abilities:** Time Shift, Echo Sight (via the Time Core on his wrist).
- **Look:** Dark hair, teal explorer jacket, red scarf, cyan Time Core glow.
- **Voice:** Curious, determined, observant. Short sentences; asks questions.
- **Canon note:** His ancestry is **not** hinted before Chapter 7 (revealed Level 17).

## Aerin — The Nature Keeper
- **Joins:** Level 3, *The Keeper of Leaves*.
- **Ability:** Nature Manipulation — wakes sleeping buds into vine ladders and root bridges
  (implemented; first used on the optional Level 2 route on replay).
- **Look:** Brown hair, green jacket, leaf-green accents. No Time Core.
- **Voice:** Calm and grounded; speaks about the forest as if it were alive.

## Kael — The Time Walker
- **Joins:** Level 6, *The Frozen Hour* — found inside a temporal anomaly; recognises the Time Core.
- **Ability:** Temporal Control.
- **Look:** Silver-white hair, dark violet coat, purple accents.
- **Voice:** Experienced and guarded; answers with fewer words than asked.

## Nyra — The Engineer
- **Joins:** Level 10, *The Engineer* — repairing a Chronari generator.
- **Ability:** Tech Manipulation.
- **Look:** Auburn hair, amber jacket, gold accents.
- **Voice:** Analytical and quick; thinks out loud about how things work.

## The Keeper (antagonist, not playable)
Revealed gradually. In Level 1 only an unnamed whisper. Identity and intentions become clear in
Level 18; confrontation in Level 20.

## Implementation
Stats, colours and voice notes are in `src/shared/Config/CharacterConfig.luau`. Characters are built
at runtime from `HumanoidDescription` colours plus simple signature parts (hair, scarf, Time Core).
These are greybox stand-ins for final models.
