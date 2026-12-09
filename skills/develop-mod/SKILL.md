---
name: develop-mod
description: Implements a Balatro mod's PAWS phases with Steamodded - pure logic first with busted tests, then SMODS objects, localization, placeholder art and docs - and collects in-game checks as human pending items. Use when working on the tasks of a Balatro mod (paws-work, paws-next) or when the person asks to build or change a mod's cards.
---

# develop-mod

This skill adds the Balatro specifics to PAWS `paws-work`; PAWS decides the order of
work, the gates and when to commit. Read `BALATRO_MODS_METHODOLOGY.md` sections 4 to 8
and the mod's `ARCHITECTURE.md` before the first change.

## For each task

1. **Rules first.** Put every number, probability and scaling rule in `src/logic.lua` as a
   pure function and write its `busted` spec in `tests/` before using it.
2. **Objects.** Define the SMODS objects in `src/<feature>.lua` (loaded from `main.lua`),
   state in `config.extra`, values shown through `loc_vars`, effects in `calculate` calling
   the logic module. Check `references/steamodded-cheatsheet.md` for contexts and return keys,
   and `references/known-pitfalls.md` before finishing.
3. **Object specs.** Add a spec that loads the file against `tests/stubs/smods.lua` and checks
   registration, `loc_vars` and `calculate` for the contexts the object uses (including the
   ones it must ignore). Extend the stub only with what the spec needs.
4. **Text.** Every visible string goes in `localization/en-us.lua` (and other languages the mod ships).
5. **Art.** Use placeholder sprites in `assets/1x` and `assets/2x` (exact double size). Real
   art is a `human` pending item.
6. **Lovely only as a last resort.** If no SMODS hook can do it, write the narrowest patch in
   `lovely/<name>.toml` and document why in `ARCHITECTURE.md`.
7. **Docs in the same change.** `ARCHITECTURE.md` (objects table, contexts, state, patches),
   `README.md` (player words only), `CHANGELOG.md` under `[Unreleased]`. Never bump the version.
8. **Check.** `luacheck . && busted` before each commit (PAWS `quick`); the full level before
   closing a phase.

## In-game checks

Anything only the game can show (it appears in the shop, triggers, scores, saves and loads,
no crash with popular mods) is not run by the agent. At the end of the phase run
`generate-test-battery` and add one PAWS `human` pending item per check, with a `Verify`
line. Ask the person for all of them together, with `install-mod` already done, instead of
one at a time.

## Logs

When the person reports a crash, read the newest Lovely log (`install-mod -Log`) before changing code.
