# Balatro Mods — Shared Workspace Context

This is the canonical workspace context for every AI agent working under
`Balatro_Mods/` (Claude Code, Codex, Gemini CLI and others). A mod's own
`AGENTS.md`, `CLAUDE.md` or `GEMINI.md` points here instead of copying shared
rules. Keep this file short and accurate; the full convention lives in
[BALATRO_MODS_METHODOLOGY.md](BALATRO_MODS_METHODOLOGY.md).

## What this workspace is

A collection of **independent** Balatro mods written in Lua for
[Steamodded](https://docs.smods.dev) (SMODS) on top of
[Lovely](https://github.com/ethangreen-dev/lovely-injector). Each mod is its own
git repository and its own PAWS project. `Balatro_Mods/` itself is a plain
folder, not a git repository.

## Layout

```
Balatro_Mods/
├── BalatroKit/            this repository: shared guidance, skills, template
├── Balatro-<ModName>/     one independent git repo per mod (a PAWS project)
├── reference/             not a git repo: extracted game source (read-only, never committed)
└── sandbox/               not a git repo: throwaway experiments
```

Inside a mod, BalatroKit is the submodule `external/BalatroKit`.

## Decisions already made

- **One repository per mod**, named `Balatro-<ModName>` (PascalCase `ModName`), with the GitHub topic `balatro-mod`. The SMODS `id` is the lowercase snake case of the name (`my_mod`) and the `prefix` a short unique lowercase string (3 to 6 letters).
- **PAWS manages each mod.** A mod is created through `create-mod`, which runs PAWS `paws-setup` with the `desktop-app` profile (PAWS has no `mod` profile) and then applies the BalatroKit template. PAWS is the highest authority on how the project is managed: its plan, gates, reviewers, pending items and who decides. BalatroKit only supplies what is Balatro-specific.
- **Target:** Steamodded `>=1.*` and Lovely `>=0.6`, declared in the mod's metadata `dependencies`. Other API mods (Talisman, Cryptid lib, etc.) are dependencies only when the mod really needs them.
- **No game code in repositories.** Balatro's source (from `Balatro.exe`) is copyrighted: it may be extracted to `reference/` for reading, never committed, quoted at length or redistributed. Lovely patches target it by pattern instead.
- **Prefer the SMODS API over Lovely patches.** A Lovely patch (`lovely.toml` or `lovely/*.toml`) is used only when no SMODS object, hook or `calculate` context can do the job; each patch is documented in `ARCHITECTURE.md` with why.
- **Tests:** `quick` = `luacheck` + `busted` (pure logic tested against a stub of SMODS), `full` = `quick` + metadata and asset validation + packaging dry run. In-game checks cannot be run by an agent: each one becomes a PAWS `human` pending item, asked for together at the end of a phase.
- **Environments (PAWS `desktop-app` mapping):** `local` = the mod linked into the r2modman `Debug` profile or the game's Mods folder (`install-mod`); `staging` = GitHub pre-release `vX.Y.Z-rc.N` with the exact zip; `production` = GitHub release `vX.Y.Z`, then the Balatro Mod Index (and Thunderstore when enabled). Rollback = a patch release restoring the previous code.
- **Author identity:** the visible author is `Osmar Briones` (metadata `author`, README credits). The prefix and `id` are technical identifiers only.
- **Player-facing README** (what players see and do, no code terms) and **technical `ARCHITECTURE.md`** (objects, hooks, patches, state). README has an `## Issues & Bug Reports` section pointing to the repository's GitHub Issues.
- **Versioning:** changes stay under `## [Unreleased]` in `CHANGELOG.md`; the version in the metadata is only bumped by `publish-mod` when the person asks for a release.
- **Portability:** scripts run on PowerShell 7 or Windows PowerShell (resolve with `$ps = if (Get-Command pwsh -ErrorAction SilentlyContinue) { 'pwsh' } else { 'powershell' }`), never hardcode a personal path, and degrade with an actionable warning when the game, `gh` or a token is missing. The Mods folder comes from `BALATRO_MODS_DIR`, falling back to the platform default (methodology section 9).
- **Don't commit build output:** `dist/` and any `.zip` are gitignored.

## Shared skills (`skills/`)

| Skill | Use it to |
|---|---|
| `refine-mod-concept` | Turn a raw idea into a complete Mod Concept Specification (cards, effects, numbers, edge cases) |
| `create-mod` | Create the PAWS project, apply the template, create the GitHub repository, link BalatroKit |
| `develop-mod` | Implement the plan with SMODS, tests first, docs in sync |
| `install-mod` | Link or copy the mod into the r2modman `Debug` profile or the game's Mods folder for local testing, and remove it |
| `package-mod` | Validate metadata and assets and build `dist/<id>.zip` |
| `publish-mod` | Release: changelog promotion, version sync, tag, GitHub release, Mod Index entry |
| `generate-test-battery` | Produce the in-game checklist that becomes `human` pending items |

## Coordination

Several agents may work here. Before editing: read this file, the mod's
`ARCHITECTURE.md` and PAWS state (`node .paws/bin/paws.mjs status`); identify the
owning repository and preserve unrelated uncommitted work. Sync the BalatroKit
submodule once per task (`git submodule update --remote external/BalatroKit`),
read `VERSION.md` and this file when it changed, and commit the new pointer with
the task's changes. A change to BalatroKit itself is made and committed in this
repository, with a `CHANGELOG.md` entry and a version bump.
