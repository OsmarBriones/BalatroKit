# Known pitfalls

Problems that already happened or are well known. Check this list when planning a
mod and before finishing a task; add an entry when a new problem costs time.

| Pitfall | What to do |
|---|---|
| Scaling a joker's value when Blueprint copies it | Only change `card.ability.extra` when `not context.blueprint` |
| `end_of_round` fires several times (per card and repetition) | Guard with `context.end_of_round and not context.individual and not context.repetition` (check the current SMODS docs) |
| Strings typed in `calculate` or `loc_txt` mixed with localization files | Keep all text in `localization/`; one source per string |
| 2x asset not exactly double the 1x one | Sprites look blurry or misaligned; `package-mod` checks it |
| Same `prefix` in two mods | Keys collide; `package-mod` checks the sibling mods |
| Committing extracted game code | Never: it is copyrighted. Read it in `reference/` only |
| Linking the whole repository into the Mods folder loads extra `.json` files | Keep only the SMODS metadata `.json` at the repository root (PAWS files live under `.paws/`); if a conflict appears, use `install-mod -Copy` |
| `math.random` in effects | Breaks seeded runs; use `pseudorandom` with a key |
| Lua 5.2+ syntax (`goto`, `//`, `<const>`) | Balatro runs LuaJIT (5.1): `luacheck` with `std = "luajit"` catches it |
