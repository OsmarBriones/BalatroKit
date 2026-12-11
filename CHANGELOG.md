# Changelog

All notable changes to BalatroKit are recorded here. Versions follow SemVer.

## [Unreleased]

## [0.3.0] - 2026-12-11

### Added

- Steamodded cheat sheet: mod-level `config.lua`, `config_tab` with `create_slider`, mod `calculate`, run state in `G.GAME`, new vs continued runs (learned from Balatro-ShoppingSpree).
- Known pitfalls: Steamodded's `current_round.voucher` table; when to change the state a new run starts in.

### Changed

- Template `.luacheckrc`: a mod may set fields on `SMODS.current_mod` (`calculate`, `config_tab`) while the rest of `SMODS` stays read-only; knows the game's `create_slider`.

## [0.2.0] - 2026-12-10

### Added

- r2modman test profile: `install-mod -Profile <name>` links (or with `-Copy` copies) a mod into `<r2modman data>/Balatro/profiles/<name>/mods`, removes it, and reads that profile's Lovely log. `R2MODMAN_DATA_DIR` overrides the data folder.
- `create-mod.ps1` links each new mod into the `Debug` profile when it exists (`-TestProfile` changes or disables it), like RepoKit's PostBuild deploy.
- Methodology section 9 documents the `Debug` profile; known pitfalls cover profile resets and a hand-installed Lovely next to r2modman's.

## [0.1.1] - 2026-12-09

### Fixed

- `create-mod.ps1` and `package-mod.ps1` run on Windows PowerShell 5.1: they no longer call `[IO.Path]::GetRelativePath`, which .NET Framework lacks.
- Scripts read and write text as UTF-8 without BOM on Windows PowerShell 5.1 too (it defaulted to the ANSI code page, which corrupts characters such as `¡` or `á`).
- `create-mod.ps1` adds the template's `.gitignore` entries (`dist/`, `*.zip`) to the `.gitignore` PAWS already created, instead of skipping the file.
- Known pitfalls: Lovely 0.10 ships `winmm.dll` (not `version.dll`); Steamodded's harmless warnings for PAWS `.json` files in a linked mod.
- Template `.luacheckrc` knows the game's `DynaText` global (used by UI elements such as title screen text).

## [0.1.0] - 2026-12-09

### Added

- Initial workspace context and methodology for Balatro mods (Steamodded + Lovely) managed with PAWS.
- Skills: `refine-mod-concept`, `create-mod`, `develop-mod`, `install-mod`, `package-mod`, `publish-mod`, `generate-test-battery`.
- Mod template with metadata, entry point, localization, busted tests with a Steamodded stub, luacheck config and CI.
- References: Steamodded cheat sheet, known pitfalls.

### Fixed

- CI installs busted and luacheck from Ubuntu packages (luarocks under LuaJIT cannot load the manifest).
