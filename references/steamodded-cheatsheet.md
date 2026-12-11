# Steamodded cheat sheet

Quick reference for agents. The source of truth is https://docs.smods.dev: check it
when something here does not behave as written, and fix this file in the same change.

## Metadata

See `BALATRO_MODS_METHODOLOGY.md` section 4.1. Dependency constraints:
`Steamodded (>=1.*)`, `Lovely (>=0.6)`, `SomeMod (==1.0.*)`, `A | B` (either),
`>>`/`<<` strict, `~` marks pre-releases.

## Mod-level config and hooks

| Item | How |
|---|---|
| Default config | `config.lua` at the mod root returns a table (`return { bonus_money = 100 }`); Steamodded loads it into `SMODS.current_mod.config` and saves changes to `config/<id>.jkr`. `package-mod` ships `config.lua` |
| Config tab | `SMODS.current_mod.config_tab = function() return { n = G.UIT.ROOT, ... } end`; widgets such as `create_slider({ ref_table = mod.config, ref_value = "key", min, max, decimal_places })` and `create_toggle` write straight into the config. A slider can store fractions: round when reading |
| Mod `calculate` | `SMODS.current_mod.calculate = function(self, context) ... end` receives every context (for example `context.ending_shop`), with no joker needed |
| Run state | Keep it in `G.GAME.<prefix>_<name>`: it is saved with the run, so a run continued from a save keeps it |
| New run vs continued | A hook on `Game:start_run(args)` sees `args.savetext` only when a saved run is being continued |

## Common objects

| Object | Key prefix in localization | Notes |
|---|---|---|
| `SMODS.Joker` | `j_<prefix>_<key>` | `rarity` 1-4, `cost`, `blueprint_compat`, `eternal_compat`, `perishable_compat` |
| `SMODS.Consumable` | `c_<prefix>_<key>` | `set` = `Tarot`, `Planet`, `Spectral` or a custom `SMODS.ConsumableType`; `use`, `can_use` |
| `SMODS.Enhancement` | `m_<prefix>_<key>` | applied to playing cards |
| `SMODS.Seal` | `<prefix>_<key>_seal` | |
| `SMODS.Edition` | `e_<prefix>_<key>` | needs a shader |
| `SMODS.Back` (deck) | `b_<prefix>_<key>` | `apply` runs at run start |
| `SMODS.Blind` | `bl_<prefix>_<key>` | `boss = { min = n }` |
| `SMODS.Tag` | `tag_<prefix>_<key>` | |
| `SMODS.Voucher` | `v_<prefix>_<key>` | |
| `SMODS.Atlas` | — | `key`, `path` (file in `assets/1x` and `assets/2x`), `px`, `py` |

## `calculate(self, card, context)` — frequent contexts

| Context flag | When |
|---|---|
| `context.before` | after a hand is played, before scoring |
| `context.individual and context.cardarea == G.play` | once per scored card (`context.other_card`) |
| `context.repetition` | to retrigger cards (return `repetitions`) |
| `context.joker_main` | the joker's main scoring moment |
| `context.after` | after scoring |
| `context.pre_discard` / `context.discard` | before discarding / per discarded card |
| `context.end_of_round` | end of round (guard with `not context.repetition and not context.individual` when needed) |
| `context.setting_blind` | when a blind is selected |
| `context.first_hand_drawn` | first hand of the round drawn |
| `context.buying_card`, `context.selling_self`, `context.selling_card` | shop actions |
| `context.open_booster`, `context.skip_blind`, `context.reroll_shop`, `context.ending_shop` | other events |
| `context.using_consumeable` | a consumable was used (note the game's spelling) |
| `context.blueprint` | true when the call comes from Blueprint/Brainstorm: do not scale state then |

## Return table keys

`chips`, `mult`, `xmult`, `xchips`, `dollars`, `repetitions`, `message`, `colour`,
`card` (which card shows the message), `remove` (destroy a card in `destroy_card`).
Return `nil` when nothing happens.

## Text formatting in localization

`{C:mult}`, `{C:chips}`, `{X:mult,C:white}` (xmult badge), `{C:money}`, `{C:attention}`,
`{C:green}` (probabilities), `{C:inactive}`; `#1#` inserts `loc_vars().vars[1]`; `{}` resets.

## Probabilities

Use `pseudorandom('<prefix>_<key>') < G.GAME.probabilities.normal / odds` so Oops! All 6s
and seeds work; show `G.GAME.probabilities.normal` and `odds` in `loc_vars`.
