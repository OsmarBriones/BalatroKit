# Balatro Mods — Development Methodology

The full convention for Balatro mods in this workspace. The short version and
the decisions already taken are in
[BALATRO_MODS_WORKSPACE.md](BALATRO_MODS_WORKSPACE.md).

## 1. Scope and principles

- Each mod is small, independent and installable on its own with Steamodded.
- A person with no technical knowledge can get a mod built: they describe it, the agent does the development, PAWS keeps it on rails.
- Rules are written once. PAWS owns the process; this document owns what is specific to Balatro; a mod's own docs own what is specific to that mod.

## 2. PAWS integration

PAWS (Phased Agent Workflow System) is the highest authority on how each mod is
managed. PAWS has no `mod` profile, so a mod uses the **`desktop-app`** profile,
and this section is the adapter between the two.

| PAWS concept | In a Balatro mod |
|---|---|
| Profile | `desktop-app` (the closest built one: GitHub pre-release for staging, GitHub release for production, manual checks as `human` items) |
| Definition phase (`paws-define`) | Starts from the Mod Concept Specification produced by `refine-mod-concept` |
| Design phase (`paws-design`) | Seeds `docs/architecture.md`, `docs/coding-standards.md` and `docs/testing-standards.md` from sections 5 to 8 of this document. The UI design task becomes "card art and in-game look" (section 7) |
| `quickTest` | `luacheck . && busted` |
| `fullTest` | `luacheck . && busted && pwsh -File external/BalatroKit/skills/package-mod/scripts/package-mod.ps1 -ModPath . -DryRun` |
| `run` / local environment | `install-mod` links the mod into the r2modman `Debug` profile (or the Mods folder); the person opens the game |
| Local verify (smoke) | `package-mod -DryRun` (metadata, assets, Lua syntax) |
| Staging | Tag `vX.Y.Z-rc.N`: CI builds the zip and creates a GitHub pre-release |
| Production | Tag `vX.Y.Z`: CI creates the GitHub release; then the Balatro Mod Index picks the version up (section 10) |
| Rollback | `revert-commit`: a patch release restoring the previous code |
| Manual checks | One `human` pending item per in-game check, from `generate-test-battery` |

The `desktop-app` defaults that do not apply are recorded once, in the mod's
`DEVIATIONS.md` through PAWS, the first time the design phase runs: there is no
installer or code signing (resolve the signing pending item as "not applicable:
Lua mod, no binaries"), and there is no npm (the test commands above replace the
profile's npm commands in `.paws/project.json`).

Frictions found while using `desktop-app` for a mod are recorded with
`paws friction add`, so that a real `mod` profile can be built later from evidence.

## 3. Workspace layout

```
Balatro_Mods/
├── BalatroKit/
├── Balatro-<ModName>/
├── reference/      extracted game source, read-only, never committed
└── sandbox/
```

## 4. Standard mod repository layout

```
Balatro-<ModName>/
├── <id>.json               SMODS metadata (section 4.1)
├── main.lua                entry point: loads src/ files, registers objects
├── src/
│   ├── logic.lua           pure functions (no SMODS/G access): unit-tested
│   └── <feature>.lua       SMODS object definitions (jokers, consumables, ...)
├── localization/
│   └── en-us.lua           every player-visible string
├── assets/
│   ├── 1x/                 sprite atlases at 1x (Joker card: 71x95 per cell)
│   └── 2x/                 the same atlases at exactly double size
├── lovely/                 only if a Lovely patch is unavoidable
├── tests/
│   ├── stubs/smods.lua     minimal fake of SMODS, G and helpers for busted
│   └── *_spec.lua
├── docs/                   PAWS design documents
├── external/BalatroKit/    submodule
├── .paws/                  PAWS (managed)
├── .luacheckrc  .busted
├── .github/workflows/ci.yml        quick + full tests on every push
├── .github/workflows/release.yml   zip + GitHub (pre-)release on tag
├── README.md  ARCHITECTURE.md  CHANGELOG.md  LICENSE
└── PLAN.md  PENDING.md     (PAWS)
```

### 4.1 Metadata

```json
{
  "id": "my_mod",
  "name": "My Mod",
  "display_name": "My Mod",
  "author": ["Osmar Briones"],
  "description": "One or two sentences on what the player gets.",
  "prefix": "mymod",
  "main_file": "main.lua",
  "version": "0.1.0",
  "priority": 0,
  "badge_colour": "4B6584",
  "dependencies": ["Steamodded (>=1.*)", "Lovely (>=0.6)"]
}
```

`id`, `name`, `author`, `description`, `prefix` and `main_file` are required by
SMODS. `version` is required here (releases depend on it). Never reuse a prefix
across mods; `package-mod` checks it against the other folders in the workspace.

## 5. Architecture rules

- **Pure logic is separate.** Numbers, probabilities, scaling and selection rules live in `src/logic.lua` as plain functions that take values and return values. SMODS objects call them. This is what makes Tier 1 tests possible.
- **SMODS first.** Use `SMODS.Joker`, `SMODS.Consumable`, `SMODS.Enhancement`, `SMODS.Seal`, `SMODS.Edition`, `SMODS.Back`, `SMODS.Blind`, `SMODS.Tag`, `SMODS.Voucher`, `SMODS.Atlas`, `SMODS.Sound`, `SMODS.Shader` and the `calculate(self, card, context)` contexts before any Lovely patch.
- **State on the card.** Per-card state goes in `card.ability.extra` (declared in `config.extra`) so it is saved and loaded with the run. Global run state goes in `G.GAME` under a key namespaced by the prefix.
- **Every visible string in localization**, with `loc_vars` returning the values shown; no string literals in effects.
- **Lovely patches**, when unavoidable, use the narrowest `pattern` match, set `match_indent = true`, and are listed in `ARCHITECTURE.md` with the reason no SMODS hook works.

## 6. Lua coding standards

- Lua 5.1 / LuaJIT (LÖVE). No `goto`, no integer division operator, no 5.3 features.
- `local` everything; the only globals a mod creates are none. Modules return a table.
- Names: `snake_case` for locals and functions, `UPPER_SNAKE` for constants, object keys in `snake_case` (SMODS adds the prefix).
- Two-space indentation, no trailing whitespace, lines up to 120 characters (enforced by `.luacheckrc`).
- Log with `sendDebugMessage`/`sendInfoMessage` (SMODS logger) using the mod id as the logger name; no `print` in released code.
- Debug helpers (spawn a card, force a context) exist only behind a config option that is off by default.

## 7. Art and assets

- Atlas cells: Jokers and consumables 71x95 at 1x; 2x is exactly 142x190 per cell. `package-mod` checks every 1x file has a 2x twin of exactly double size.
- Until the person provides art, use placeholder art (a coloured frame with the card name); the art task is a `human` pending item and never blocks a phase.
- The mod icon (`icon_path`, optional) follows the same 1x/2x rule.
- The Mod Index thumbnail (`thumbnail.jpg`, up to 1920x1080) is prepared by `publish-mod`.

## 8. Testing strategy

| Tier | What | Who runs it | PAWS level |
|---|---|---|---|
| 1 | `busted` unit tests of `src/logic.lua` and of object definitions loaded against `tests/stubs/smods.lua` (they register, their `loc_vars` and `calculate` return the expected tables for given contexts) | agent, CI | `quick` |
| 1 | `luacheck` static analysis | agent, CI | `quick` |
| 2 | Metadata, localization keys, 1x/2x assets, Lua syntax of every file, packaging dry run | agent, CI | `full` |
| 3 | In-game checks (the card appears, triggers, scores as described, saves and loads, no crash with common mods) | the person | `human` pending items |

Tests come with every change (PAWS rule). A change that cannot be tested
outside the game still gets a Tier 1 test of the logic it calls and a Tier 3
check.

## 9. Local environment

`install-mod` links (or copies with `-Copy`) the mod folder into the Mods folder:

| Platform | Default Mods folder |
|---|---|
| Windows | `%AppData%\Balatro\Mods` |
| macOS | `~/Library/Application Support/Balatro/Mods` |
| Linux (Proton) | `~/.local/share/Steam/steamapps/compatdata/2379780/pfx/drive_c/users/steamuser/AppData/Roaming/Balatro/Mods` |

`BALATRO_MODS_DIR` overrides it. Logs are in the Lovely log folder next to the
Mods folder (`Mods/lovely/log`); `install-mod -Log` prints the newest one.

**r2modman test profile.** For testing while developing, mods also live in an r2modman
profile named `Debug` (the same convention as R.E.P.O. mods). r2modman runs Balatro with
Lovely's `--mod-dir` pointing at the profile's own `mods` folder, so that profile holds
Steamodded (installed through r2modman) and the mods under development, apart from the
mods a Steam launch loads. `install-mod -Profile Debug` links the working copy there;
because Lua is not compiled, a saved edit is live on the next game start with no deploy
step. `create-mod` does it for every new mod when the profile exists.

| Platform | r2modman profile folder |
|---|---|
| Windows | `%AppData%\r2modmanPlus-local\Balatro\profiles\<Profile>` |
| macOS | `~/Library/Application Support/r2modmanPlus-local/Balatro/profiles/<Profile>` |
| Linux | `~/.config/r2modmanPlus-local/Balatro/profiles/<Profile>` |

`R2MODMAN_DATA_DIR` overrides the `r2modmanPlus-local` part when r2modman has a custom
data folder. `install-mod -Log -Profile Debug` reads that profile's Lovely log.

## 10. Release and distribution

1. `publish-mod` (after the person asks for a release, and with PAWS gates green) promotes `[Unreleased]` in `CHANGELOG.md`, sets `version` in the metadata, commits and tags.
2. CI (`release.yml`) builds `dist/<id>.zip` (a stable name, so `releases/latest/download/<id>.zip` always points at the newest version; it holds one folder `<id>/` with: metadata, `main.lua`, `src/`, `localization/`, `assets/`, `lovely/`, README, LICENSE) and creates the GitHub release; an `-rc.N` tag creates a pre-release (staging).
3. **Balatro Mod Index:** the first release opens a PR to the index with `mods/OsmarBriones@<ModName>/meta.json`, `description.md` and `thumbnail.jpg`, with `downloadURL` pointing at the latest release asset and `automatic-version-check: true`, so later versions are picked up without new PRs. Opening that PR is outward-facing: the person confirms it.
4. **Thunderstore** (optional, per mod): when enabled, CI also publishes with `tcli` using the `THUNDERSTORE_TOKEN` secret.

## 11. Documentation per mod

- `README.md` (players): what it adds, how to install (Steamodded + Lovely), config, compatibility, `## Issues & Bug Reports`, credits. At most one `## What's new` with the last 7 days.
- `ARCHITECTURE.md` (developers and agents): objects and keys, contexts used, state, Lovely patches and why, known interactions.
- `CHANGELOG.md`: Keep a Changelog, `[Unreleased]` until a release.

## 12. Git hygiene

Small commits with clear messages (PAWS defines when the agent commits and pushes).
Never commit `dist/`, zips, game files or extracted source.
