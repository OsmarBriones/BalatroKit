---
name: generate-test-battery
description: Generates the in-game test checklist for a Balatro mod from its concept, ARCHITECTURE.md and code, and turns each check into a PAWS human pending item. Use at the end of a phase, before a release, or when the person asks what to test in the game.
---

# generate-test-battery

Read the Mod Concept Specification, `ARCHITECTURE.md`, `src/` and `localization/`.
Write a checklist the person can follow without technical knowledge, in their language.

## Sections

1. **Setup.** `install-mod` done (say which mode), Steamodded and Lovely versions, a new run
   with the seed if one helps (DebugPlus can spawn cards: say how, if the person has it).
2. **It loads.** The mod appears in the Mods menu with its badge; no error on start.
3. **Each object, happy path.** How to get it (shop, pack, spawn), what the card text says,
   what should happen when it triggers, the exact expected score change for a simple hand.
4. **Edge cases.** Debuffed, copied by Blueprint/Brainstorm, sold, destroyed, at scaling
   limits, with zero cards, with duplicates.
5. **Persistence.** Save, quit to menu, continue: values kept.
6. **Compatibility.** With one or two popular mods if the person uses them.
7. **Logs.** What to send if something fails (`install-mod -Log`).

## PAWS

Add one `human` pending item per numbered check through `paws-pending`, each with a
`Verify` line (what the person confirms) and the phase as origin. Ask for all of them
together at the end of the phase.
