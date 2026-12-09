# __MOD_NAME__ — Architecture

Technical reference for developers and agents. Player-facing text belongs in
`README.md`. Shared conventions: `external/BalatroKit/BALATRO_MODS_METHODOLOGY.md`.

## Identity

| Item | Value |
|---|---|
| SMODS id | `__MOD_ID__` |
| Prefix | `__PREFIX__` |
| Entry point | `main.lua` |

## Objects

| Key | Type | Effect | Contexts used | State (`ability.extra`) |
|---|---|---|---|---|
| `j___PREFIX___example` | Joker | +mult per card played | `joker_main` | `mult_per_card` |

## Pure logic (`src/logic.lua`)

| Function | Rule |
|---|---|
| `example_mult(base, card_count)` | `base * card_count`, 0 for an empty hand |

## Lovely patches

None.

## Known interactions

None recorded.
