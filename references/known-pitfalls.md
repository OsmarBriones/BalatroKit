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
| Linking the whole repository into the Mods folder loads extra `.json` files | Steamodded logs "Found invalid metadata JSON file ..., ignoring" for `.paws/*.json` and `.claude/*.json`: harmless. Keep only the SMODS metadata `.json` at the repository root; if a real conflict appears, use `install-mod -Copy` |
| Looking for Lovely's `version.dll` | Since Lovely 0.10 the Windows file next to `Balatro.exe` is `winmm.dll` (older releases used `version.dll`); deleting it uninstalls Lovely |
| Deleting or resetting an r2modman profile that holds a linked mod | Run `install-mod -Remove -Profile <name>` first, so nothing r2modman does can reach the working copy through the link |
| Lovely installed by hand (`winmm.dll` next to `Balatro.exe`) and through r2modman | Both may try to load; if an r2modman launch logs Lovely twice or crashes at start, move the hand-installed `winmm.dll` to a backup folder (Steam launches then run unmodded) |
| `math.random` in effects | Breaks seeded runs; use `pseudorandom` with a key |
| Lua 5.2+ syntax (`goto`, `//`, `<const>`) | Balatro runs LuaJIT (5.1): `luacheck` with `std = "luajit"` catches it |
| Reading `G.GAME.current_round.voucher` as a key | Under Steamodded it is a table (a list of keys plus a `spawn` map), filled by `SMODS.get_next_vouchers()`; read the list, never compare it to a string |
| Changing the state a run starts in from an event | Set `G.STATE` and `G.STATE_COMPLETE = false` right after the original `Game:start_run` returns : the first `Game:update` after it builds whatever `G.STATE` names (the blind select by default) |
